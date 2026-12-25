import 'package:drift/drift.dart';

import '../domain/models.dart';
import 'db/database.dart';
import 'db/mappers.dart';

/// The change would leave no active wallet to record transactions in.
final class LastActiveWalletException implements Exception {
  const LastActiveWalletException();
}

/// The wallet has transactions, so it can only be archived.
final class WalletInUseException implements Exception {
  const WalletInUseException();
}

class WalletRepository {
  WalletRepository(this._db);

  final AppDatabase _db;

  /// In the user's order, with archived wallets.
  Stream<List<Wallet>> watchAll() {
    final query = _db.select(_db.wallets)
      ..orderBy([
        (w) => OrderingTerm.asc(w.sortOrder),
        (w) => OrderingTerm.asc(w.id),
      ]);
    return query.map((row) => row.toModel()).watch();
  }

  /// The balance of every wallet by id, with archived wallets.
  Stream<Map<String, int>> watchBalances() => _db
      .customSelect(
        '''
        SELECT id, opening_balance
          + COALESCE((
              SELECT SUM(CASE type WHEN 'income' THEN amount ELSE -amount END)
              FROM transactions WHERE wallet_id = wallets.id), 0)
          + COALESCE((
              SELECT SUM(amount)
              FROM transactions WHERE to_wallet_id = wallets.id), 0)
          AS balance
        FROM wallets
        ''',
        readsFrom: {_db.wallets, _db.transactions},
      )
      .watch()
      .map(
        (rows) => {
          for (final row in rows)
            row.read<String>('id'): row.read<int>('balance'),
        },
      );

  /// Adds the wallet, or replaces the one with the same id.
  Future<void> save(Wallet w) => _keepingOneActive(
    () => _db.into(_db.wallets).insertOnConflictUpdate(w.toCompanion()),
  );

  /// The place after every wallet, archived ones included.
  Future<int> nextSortOrder() async {
    final last = _db.wallets.sortOrder.max();
    final query = _db.selectOnly(_db.wallets)..addColumns([last]);
    return ((await query.getSingle()).read(last) ?? -1) + 1;
  }

  Future<void> reorder(List<String> ids) => _db.batch((batch) {
    for (final (index, id) in ids.indexed) {
      batch.update(
        _db.wallets,
        WalletsCompanion(sortOrder: Value(index)),
        where: (w) => w.id.equals(id),
      );
    }
  });

  /// Throws a [LastActiveWalletException] for the last active wallet.
  Future<void> setArchived(String id, bool archived) => _keepingOneActive(
    () => (_db.update(_db.wallets)..where((w) => w.id.equals(id))).write(
      WalletsCompanion(archived: Value(archived)),
    ),
  );

  /// Throws a [WalletInUseException] for a wallet with transactions, and a
  /// [LastActiveWalletException] for the last active one.
  Future<void> delete(String id) => _keepingOneActive(() async {
    if (await hasTxns(id)) throw const WalletInUseException();
    await (_db.delete(_db.wallets)..where((w) => w.id.equals(id))).go();
  });

  /// Whether money ever left or reached the wallet.
  Future<bool> hasTxns(String id) async {
    final query = _db.select(_db.transactions)
      ..where((t) => t.walletId.equals(id) | t.toWalletId.equals(id))
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  /// Undoes [change] when no active wallet is left after it.
  Future<void> _keepingOneActive(Future<void> Function() change) =>
      _db.transaction(() async {
        await change();
        final active = _db.select(_db.wallets)
          ..where((w) => w.archived.not())
          ..limit(1);
        if (await active.getSingleOrNull() == null) {
          throw const LastActiveWalletException();
        }
      });
}
