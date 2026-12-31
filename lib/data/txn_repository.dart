import 'package:drift/drift.dart';

import '../core/local_date.dart';
import '../domain/budget_rules.dart';
import '../domain/daily_allowance.dart';
import '../domain/budget_period.dart';
import '../domain/models.dart';
import 'db/database.dart';
import 'db/mappers.dart';
import 'settings_repository.dart';

/// A transaction cannot be moved to a day after today.
final class FutureDateException implements Exception {
  const FutureDateException();
}

/// Money that came in and went out.
final class FlowTotals {
  const FlowTotals({required this.inflow, required this.outflow});

  final int inflow;
  final int outflow;
}

class TxnRepository {
  /// [now] gives the time of an edit.
  TxnRepository(this._db, {this._now = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _now;

  $TransactionsTable get _txns => _db.transactions;

  /// Null when there is no such transaction.
  Future<Txn?> find(String id) async => (await _row(id))?.toModel();

  /// Newest first. A wallet's transactions include transfers it received.
  Stream<List<Txn>> watch({DateRange? range, String? walletId, int? limit}) {
    final query = _db.select(_txns)
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    if (range != null) query.where((_) => _isIn(range));
    if (walletId != null) {
      query.where(
        (t) => t.walletId.equals(walletId) | t.toWalletId.equals(walletId),
      );
    }
    if (limit != null) query.limit(limit);
    return query.map((row) => row.toModel()).watch();
  }

  /// Days without spending are left out.
  Stream<Map<LocalDate, int>> watchSpentByDay(DateRange range) =>
      _spentBy(_txns.date, range).watch().map(
        (entries) => {
          for (final (date, spent) in entries) LocalDate.parse(date): spent,
        },
      );

  Stream<Map<String, int>> watchSpentByCategory(DateRange range) =>
      _spentBy(_txns.categoryId, range).watch().map(_toMap);

  Stream<Map<String, int>> watchSpentByWallet(DateRange range) =>
      _spentBy(_txns.walletId, range).watch().map(_toMap);

  /// Income and spending. Transfers count only for a single wallet, because
  /// they do not change the total of all wallets.
  Stream<FlowTotals> watchTotals(DateRange range, {String? walletId}) {
    Expression<bool> isType(TxnType type) => _txns.type.equalsValue(type);

    var isInflow = isType(TxnType.income);
    var isOutflow = isType(TxnType.expense);
    if (walletId != null) {
      isInflow =
          (isInflow & _txns.walletId.equals(walletId)) |
          _txns.toWalletId.equals(walletId);
      isOutflow =
          (isOutflow | isType(TxnType.transfer)) &
          _txns.walletId.equals(walletId);
    }
    final inflow = _txns.amount.sum(filter: isInflow);
    final outflow = _txns.amount.sum(filter: isOutflow);
    final query = _db.selectOnly(_txns)
      ..addColumns([inflow, outflow])
      ..where(_isIn(range));
    return query
        .map(
          (row) => FlowTotals(
            inflow: row.read(inflow) ?? 0,
            outflow: row.read(outflow) ?? 0,
          ),
        )
        .watchSingle();
  }

  /// The number of transactions of each category, expenses and income.
  Future<Map<String, int>> categoryUse(DateRange range) async {
    final count = countAll();
    final query = _db.selectOnly(_txns)
      ..addColumns([_txns.categoryId, count])
      ..where(_isIn(range) & _txns.categoryId.isNotNull())
      ..groupBy([_txns.categoryId]);
    return {
      for (final row in await query.get())
        row.read(_txns.categoryId)!: row.read(count)!,
    };
  }

  /// The wallet of the last transaction created, or the first active wallet
  /// when that one is archived. Null without an active wallet.
  Future<String?> lastUsedWalletId() async {
    final wallets = _db.wallets;
    final latest =
        _db.select(_txns).join([
            innerJoin(wallets, wallets.id.equalsExp(_txns.walletId)),
          ])
          ..orderBy([
            OrderingTerm.desc(_txns.createdAt),
            OrderingTerm.desc(_txns.id),
          ])
          ..limit(1);
    final wallet = (await latest.getSingleOrNull())?.readTable(wallets);
    if (wallet != null && !wallet.archived) return wallet.id;

    final firstActive = _db.select(wallets)
      ..where((w) => w.archived.not())
      ..orderBy([
        (w) => OrderingTerm.asc(w.sortOrder),
        (w) => OrderingTerm.asc(w.id),
      ])
      ..limit(1);
    return (await firstActive.getSingleOrNull())?.id;
  }

  /// Adds the transaction, or edits the one with the same id. Returns the
  /// budget limit this made the current period cross, if any.
  ///
  /// An edit keeps the creation time. Throws a [FutureDateException] for a
  /// day after [today], unless the transaction already was on that day: it
  /// may have been saved before the phone's clock was moved back.
  Future<BudgetAlert?> save(Txn txn, {required LocalDate today}) =>
      _db.transaction(() async {
        final saved = await _row(txn.id);
        if (txn.date.isAfter(today) && txn.date != saved?.date) {
          throw const FutureDateException();
        }

        final budgets = await _activeBudgets();
        final period = (await SettingsRepository(_db).load()).budgetPeriod;
        final before = await _spentAgainst(budgets, today, period);
        await _write(
          saved == null
              ? txn
              : txn.copyWith(createdAt: saved.createdAt, updatedAt: _now()),
        );
        return budgetAlert(
          limits: {
            for (final budget in budgets)
              budget.categoryId: budget.categoryId == null
                  ? monthBudgetFor(budget, today, period: period)
                  : budget.amount,
          },
          before: before,
          after: await _spentAgainst(budgets, today, period),
        );
      });

  Future<void> delete(String id) =>
      (_db.delete(_txns)..where((t) => t.id.equals(id))).go();

  /// Undoes [delete], with the same id and times.
  Future<void> restore(Txn txn) => _write(txn);

  Future<TxnRow?> _row(String id) =>
      (_db.select(_txns)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> _write(Txn txn) =>
      _db.into(_txns).insertOnConflictUpdate(txn.toCompanion());

  /// Without the budgets of archived categories.
  Future<List<Budget>> _activeBudgets() {
    final categories = _db.categories;
    final query = _db.select(_db.budgets).join([
      leftOuterJoin(
        categories,
        categories.id.equalsExp(_db.budgets.categoryId),
        useColumns: false,
      ),
    ])..where(categories.archived.isNull() | categories.archived.not());
    return query.map((row) => row.readTable(_db.budgets).toModel()).get();
  }

  /// The spending of the current period that counts against each of [budgets],
  /// keyed like them by category id.
  Future<Map<String?, int>> _spentAgainst(
    List<Budget> budgets,
    LocalDate today,
    BudgetPeriod? period,
  ) async {
    Future<Map<String, int>> spentIn(DateRange range) async =>
        _toMap(await _spentBy(_txns.categoryId, range).get());

    final spent = <String?, int>{
      ...await spentIn(DateRange(budgetDays(period, today).start, today)),
    };
    for (final general in budgets.where((b) => b.categoryId == null)) {
      final counted = await spentIn(
        countedDays(general, today, period: period),
      );
      spent[null] = counted.values.fold(0, (sum, amount) => sum + amount);
    }
    return spent;
  }

  /// Total expenses in [range] for each value of [column].
  Selectable<(String, int)> _spentBy(
    GeneratedColumn<String> column,
    DateRange range,
  ) {
    final spent = _txns.amount.sum();
    final query = _db.selectOnly(_txns)
      ..addColumns([column, spent])
      ..where(_isIn(range) & _txns.type.equalsValue(TxnType.expense))
      ..groupBy([column]);
    return query.map((row) => (row.read(column)!, row.read(spent)!));
  }

  /// Days are saved as text that sorts by date.
  Expression<bool> _isIn(DateRange range) =>
      _txns.date.isBetweenValues(range.start.toIso(), range.end.toIso());
}

Map<String, int> _toMap(List<(String, int)> entries) => {
  for (final (key, value) in entries) key: value,
};
