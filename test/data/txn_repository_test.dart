import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/budget_period.dart';
import 'package:msrofy/domain/budget_rules.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';
import '../support/txns.dart';

void main() {
  late AppDatabase db;
  late TxnRepository txns;
  late WalletRepository wallets;
  late Map<String, String> categories;
  final clock = DateTime.utc(2026, 12, 25, 18, 30);
  final tomorrow = demoToday.addDays(1);

  setUp(() async {
    db = testDb();
    txns = TxnRepository(db, now: () => clock);
    wallets = WalletRepository(db);
    categories = await categoryIds(db);
  });
  tearDown(() => db.close());

  /// Cash, bank and savings, in this order.
  Future<void> addWallets() async {
    for (final (index, id) in ['cash', 'bank', 'savings'].indexed) {
      await wallets.save(
        Wallet(
          id: id,
          name: id,
          color: WalletColor.lime,
          openingBalance: 0,
          sortOrder: index,
        ),
      );
    }
  }

  Future<void> saveAll(List<Txn> list) async {
    for (final t in list) {
      await txns.save(t, today: demoToday);
    }
  }

  Txn expense(
    String id, {
    String category = 'groceries',
    String wallet = 'cash',
    String date = '2026-12-25',
    int amount = 1000,
    int minute = 0,
    String? note,
  }) => txn(
    id,
    category: categories[category],
    wallet: wallet,
    date: date,
    amount: amount,
    minute: minute,
    note: note,
  );

  Future<Txn> byId(String id) async =>
      (await txns.watch().first).singleWhere((t) => t.id == id);

  group('watch', () {
    Future<List<String>> ids({
      DateRange? range,
      String? walletId,
      int? limit,
    }) async => [
      for (final t
          in await txns
              .watch(range: range, walletId: walletId, limit: limit)
              .first)
        t.id,
    ];

    setUp(() async {
      await addWallets();
      await saveAll([
        expense('older-day', date: '2026-12-20', minute: 9),
        expense('b', minute: 1),
        expense('c', minute: 1, wallet: 'bank'),
        expense('newest', minute: 2),
        txn(
          'to-bank',
          type: TxnType.transfer,
          toWallet: 'bank',
          date: '2026-12-10',
        ),
      ]);
    });

    test('is newest first by day, creation time, then id', () async {
      expect(await ids(), ['newest', 'c', 'b', 'older-day', 'to-bank']);
    });

    test('limits the number', () async {
      expect(await ids(limit: 2), ['newest', 'c']);
    });

    test('includes both ends of a range', () async {
      final range = DateRange(LocalDate(2026, 12, 10), LocalDate(2026, 12, 20));
      expect(await ids(range: range), ['older-day', 'to-bank']);
    });

    test('a wallet includes the transfers it received', () async {
      expect(await ids(walletId: 'bank'), ['c', 'to-bank']);
    });
  });

  test('find gives one transaction, or null', () async {
    await addWallets();
    await saveAll([expense('a', note: 'x'), expense('b')]);
    expect(await txns.find('a'), await byId('a'));
    expect(await txns.find('gone'), isNull);
  });

  group('totals', () {
    final range = DateRange(LocalDate(2026, 12, 24), demoToday);

    setUp(() async {
      await addWallets();
      await saveAll([
        expense('too-old', date: '2026-12-23', amount: 500),
        expense('first-day', date: '2026-12-24', amount: 10),
        expense('today-1', amount: 20),
        expense('today-2', amount: 30, category: 'dining', wallet: 'bank'),
        txn('income', type: TxnType.income, category: categories['salary']),
        txn('transfer', type: TxnType.transfer, toWallet: 'bank', amount: 7),
      ]);
    });

    test('by day count expenses only', () async {
      expect(await txns.watchSpentByDay(range).first, {
        LocalDate(2026, 12, 24): 10,
        demoToday: 50,
      });
    });

    test('of a wallet include transfers on both sides', () async {
      Future<(int, int)> flows(String id) async {
        final totals = await txns.watchTotals(range, walletId: id).first;
        return (totals.inflow, totals.outflow);
      }

      expect(await flows('cash'), (1000, 37));
      expect(await flows('bank'), (7, 30));
      expect(await flows('savings'), (0, 0));
    });

    test('category use counts transactions of both types', () async {
      expect(await txns.categoryUse(range), {
        categories['groceries']: 2,
        categories['dining']: 1,
        categories['salary']: 1,
      });
    });

    test('update after a new transaction', () async {
      final seen = <int>[];
      final subscription = txns
          .watchTotals(range)
          .listen((totals) => seen.add(totals.outflow));
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await saveAll([expense('new', amount: 5)]);
      await pumpEventQueue();
      expect(seen, [60, 65]);
    });
  });

  group('save', () {
    setUp(addWallets);

    test('keeps every field of a new transaction', () async {
      final t = expense('t', note: 'قهوة');
      await saveAll([t]);
      expect(await txns.watch().first, [t]);
    });

    test('refuses tomorrow', () async {
      await expectLater(
        txns.save(expense('t', date: tomorrow.toIso()), today: demoToday),
        throwsA(isA<FutureDateException>()),
      );
      expect(await txns.watch().first, isEmpty);
    });

    test('edits a later transaction only on its own day', () async {
      // Saved tomorrow, then the phone's clock went back.
      final saved = expense('t', date: tomorrow.toIso());
      await txns.save(saved, today: tomorrow);

      await txns.save(saved.copyWith(amount: 7), today: demoToday);
      expect((await byId('t')).amount, 7);

      await expectLater(
        txns.save(saved.copyWith(date: tomorrow.addDays(1)), today: demoToday),
        throwsA(isA<FutureDateException>()),
      );
      expect((await byId('t')).date, tomorrow);

      await txns.save(saved.copyWith(date: demoToday), today: demoToday);
      expect((await byId('t')).date, demoToday);
    });

    test('an edit keeps createdAt and renews updatedAt', () async {
      final original = expense('t');
      await saveAll([original]);
      final edited = original.copyWith(
        amount: 7,
        createdAt: DateTime.utc(2020),
        updatedAt: DateTime.utc(2020),
      );
      await saveAll([edited]);
      expect(await txns.watch().first, [
        edited.copyWith(createdAt: original.createdAt, updatedAt: clock),
      ]);
    });

    test('an edit can clear fields and change the type', () async {
      final original = expense('t', note: 'قهوة');
      await saveAll([original]);
      await saveAll([
        original.copyWith(
          type: TxnType.transfer,
          categoryId: () => null,
          toWalletId: () => 'bank',
          note: () => null,
        ),
      ]);
      final transfer = await byId('t');
      expect(
        (transfer.type, transfer.categoryId, transfer.toWalletId),
        (TxnType.transfer, null, 'bank'),
      );
      expect(transfer.note, isNull);

      await saveAll([original]);
      expect((await byId('t')).toWalletId, isNull);
      expect((await byId('t')).categoryId, categories['groceries']);
    });
  });

  test('restore brings back exactly what was deleted', () async {
    await addWallets();
    await saveAll([expense('t', note: 'قهوة')]);
    await saveAll([expense('t', note: 'شاي')]);
    final before = await byId('t');
    await txns.delete('t');
    expect(await txns.watch().first, isEmpty);
    await txns.restore(before);
    expect(await txns.watch().first, [before]);
  });

  group('budget alert', () {
    setUp(() => seedDemo(db));

    void expectAlert(
      BudgetAlert? alert, {
      required String? category,
      required int threshold,
      required int spent,
      required int budget,
    }) {
      expect(alert, isNotNull);
      expect(
        (alert!.categoryId, alert.threshold, alert.spent, alert.budget),
        (categories[category], threshold, spent, budget),
      );
    }

    test('for a category that passes its budget', () async {
      // Also takes the general budget past 80%, but 100% wins.
      expectAlert(
        await txns.save(expense('t', amount: 40000), today: demoToday),
        category: 'groceries',
        threshold: 100,
        spent: 254500,
        budget: 250000,
      );
    });

    test('is not repeated by the next transaction', () async {
      await txns.save(expense('t', amount: 40000), today: demoToday);
      expect(await txns.save(expense('u'), today: demoToday), isNull);
    });

    test('for an edit, counting only the difference', () async {
      final supermarket = (await txns.watch().first).firstWhere(
        (t) => t.note == 'سوبرماركت',
      );
      expect(supermarket.amount, 19000);
      expect(
        await txns.save(supermarket.copyWith(amount: 50000), today: demoToday),
        // General: 963,500 of 1,200,000. Groceries: 245,500 of 250,000.
        isA<BudgetAlert>()
            .having((a) => a.categoryId, 'categoryId', isNull)
            .having((a) => a.threshold, 'threshold', 80)
            .having((a) => a.spent, 'spent', 963500),
      );
      expectAlert(
        await txns.save(supermarket.copyWith(amount: 54500), today: demoToday),
        category: 'groceries',
        threshold: 100,
        spent: 250000,
        budget: 250000,
      );
    });

    test('never for another month, income or a transfer', () async {
      for (final t in [
        expense('november', date: '2026-11-30', amount: 900000),
        txn(
          'income',
          type: TxnType.income,
          category: categories['salary'],
          amount: 900000,
        ),
        txn(
          'transfer',
          type: TxnType.transfer,
          toWallet: 'savings',
          amount: 900000,
        ),
      ]) {
        expect(await txns.save(t, today: demoToday), isNull, reason: t.id);
      }
    });

    test('ignores the budget of an archived category', () async {
      await CategoryRepository(db).setArchived(categories['groceries']!, true);
      // Its spending still counts in the general budget.
      expectAlert(
        await txns.save(expense('t', amount: 40000), today: demoToday),
        category: null,
        threshold: 80,
        spent: 972500,
        budget: 1200000,
      );
    });

    test('uses the part of the first month since the budget began', () async {
      final budgets = BudgetRepository(db);
      for (final b in await budgets.watchAll().first) {
        await budgets.delete(b.id);
      }
      await budgets.setAmount(amount: 1200000, today: demoToday);
      expect(
        await txns.save(
          expense('before', date: '2026-12-24', amount: 260000),
          today: demoToday,
        ),
        isNull,
      );
      expectAlert(
        await txns.save(expense('t', amount: 230000), today: demoToday),
        category: null,
        threshold: 80,
        spent: 242500,
        budget: 270967,
      );
    });

    test('counts from the first day of the chosen period', () async {
      final budgets = BudgetRepository(db);
      for (final b in await budgets.watchAll().first) {
        await budgets.delete(b.id);
      }
      await SettingsRepository(db).update(
        (s) => s.copyWith(
          budgetPeriod: () =>
              BudgetPeriod(start: LocalDate(2026, 11, 20), days: 40),
        ),
      );
      // Before the budget was made, and in the month before.
      expect(
        await txns.save(
          expense('before', date: '2026-11-19', amount: 5000000),
          today: demoToday,
        ),
        isNull,
      );
      await budgets.setAmount(amount: 10000000, today: demoToday);
      final spent = await txns
          .watchSpentByDay(DateRange(LocalDate(2026, 11, 20), demoToday))
          .first;
      final sum = spent.values.fold(0, (sum, amount) => sum + amount);
      expectAlert(
        await txns.save(
          expense('t', date: '2026-11-20', amount: 8000000 - sum),
          today: demoToday,
        ),
        category: null,
        threshold: 80,
        spent: 8000000,
        budget: 10000000,
      );
    });

    test('leaves out days that are still to come', () async {
      // The clock went back to the 20th: groceries were 142,500 by then.
      expectAlert(
        await txns.save(
          expense('t', date: '2026-12-20', amount: 60000),
          today: LocalDate(2026, 12, 20),
        ),
        category: 'groceries',
        threshold: 80,
        spent: 202500,
        budget: 250000,
      );
    });
  });

  group('lastUsedWalletId', () {
    test('is the wallet of the newest created transaction', () async {
      await addWallets();
      await saveAll([
        expense('latest-day', wallet: 'savings', minute: 1),
        expense('newest', wallet: 'bank', date: '2026-12-01', minute: 2),
      ]);
      expect(await txns.lastUsedWalletId(), 'bank');
    });

    test('is the first active wallet when that one is archived', () async {
      await addWallets();
      await saveAll([
        expense('older', wallet: 'bank', minute: 1),
        expense('newest', wallet: 'savings', minute: 2),
      ]);
      await wallets.setArchived('savings', true);
      expect(await txns.lastUsedWalletId(), 'cash');
    });

    test('is the first active wallet when there are none', () async {
      await addWallets();
      await wallets.setArchived('cash', true);
      expect(await txns.lastUsedWalletId(), 'bank');
    });

    test('is null without wallets', () async {
      expect(await txns.lastUsedWalletId(), isNull);
    });
  });
}
