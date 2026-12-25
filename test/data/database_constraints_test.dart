import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/db/database.dart';

import '../support/test_db.dart';

/// Fails with this kind of constraint, and not for another reason such as a
/// misspelled column.
Matcher _violates(int extendedCode) => throwsA(
  isA<SqliteException>().having(
    (e) => e.extendedResultCode,
    'extendedResultCode',
    extendedCode,
  ),
);

// https://sqlite.org/rescode.html
final _violatesCheck = _violates(275);
final _violatesForeignKey = _violates(787);
final _violatesPrimaryKey = _violates(1555);
final _violatesUnique = _violates(2067);
final _violatesType = _violates(3091);

void main() {
  late AppDatabase db;

  // Raw SQL, because the typed API cannot even express most of these rows.
  Future<void> insert(String table, Map<String, Object?> row) =>
      db.customStatement(
        'INSERT INTO $table (${row.keys.join(', ')}) '
        'VALUES (${row.keys.map((_) => '?').join(', ')})',
        row.values.toList(),
      );

  Future<void> delete(String table, String id) =>
      db.customStatement('DELETE FROM $table WHERE id = ?', [id]);

  Future<void> insertWallet(Map<String, Object?> changes) => insert('wallets', {
    'id': 'w',
    'name': 'Wallet',
    'color': 'lime',
    'opening_balance': 0,
    'sort_order': 0,
    ...changes,
  });

  Future<void> insertCategory(Map<String, Object?> changes) =>
      insert('categories', {
        'id': 'c',
        'name': 'Category',
        'type': 'expense',
        'icon': 'cart',
        'color': 'orange',
        'sort_order': 0,
        ...changes,
      });

  Future<void> insertExpense(Map<String, Object?> changes) =>
      insert('transactions', {
        'id': 't',
        'type': 'expense',
        'amount': 1000,
        'wallet_id': 'cash',
        'category_id': 'food',
        'date': '2026-12-25',
        'created_at': 1,
        'updated_at': 1,
        ...changes,
      });

  Future<void> insertTransfer(Map<String, Object?> changes) => insertExpense({
    'type': 'transfer',
    'category_id': null,
    'to_wallet_id': 'bank',
    ...changes,
  });

  Future<void> insertBudget(Map<String, Object?> changes) => insert('budgets', {
    'id': 'b',
    'category_id': null,
    'amount': 1000,
    'start_date': '2026-12-25',
    ...changes,
  });

  setUp(() async {
    db = testDb();
    await insertWallet({'id': 'cash'});
    await insertWallet({'id': 'bank'});
    await insertCategory({'id': 'food'});
    await insertCategory({'id': 'pay', 'type': 'income'});
  });

  tearDown(() => db.close());

  group('transactions', () {
    test('accept an expense, an income and a transfer', () async {
      await insertExpense({'id': '1'});
      await insertExpense({'id': '2', 'type': 'income', 'category_id': 'pay'});
      await insertTransfer({'id': '3'});
      expect(await db.select(db.transactions).get(), hasLength(3));
    });

    test('accept amounts from 1 to the limit', () async {
      await insertExpense({'id': '1', 'amount': 1});
      await insertExpense({'id': '2', 'amount': kMaxMinor});
    });

    for (final amount in [0, -1, kMaxMinor + 1]) {
      test('refuse the amount $amount', () async {
        await expectLater(insertExpense({'amount': amount}), _violatesCheck);
      });
    }

    test('refuse a fractional amount', () async {
      await expectLater(insertExpense({'amount': 10.5}), _violatesType);
    });

    test('refuse an unknown type', () async {
      await expectLater(insertExpense({'type': 'loan'}), _violatesCheck);
    });

    test('refuse an expense without a category', () async {
      await expectLater(insertExpense({'category_id': null}), _violatesCheck);
    });

    test('refuse a category of the other type', () async {
      await expectLater(
        insertExpense({'category_id': 'pay'}),
        _violatesForeignKey,
      );
      await expectLater(insertExpense({'type': 'income'}), _violatesForeignKey);
    });

    test('refuse an unknown wallet or category', () async {
      await expectLater(insertExpense({'wallet_id': 'x'}), _violatesForeignKey);
      await expectLater(
        insertExpense({'category_id': 'x'}),
        _violatesForeignKey,
      );
      await expectLater(
        insertTransfer({'to_wallet_id': 'x'}),
        _violatesForeignKey,
      );
    });

    test('refuse an expense with a receiving wallet', () async {
      await expectLater(
        insertExpense({'to_wallet_id': 'bank'}),
        _violatesCheck,
      );
    });

    test('refuse a transfer with a category', () async {
      await expectLater(
        insertTransfer({'category_id': 'food'}),
        _violatesCheck,
      );
    });

    test('refuse a transfer without a receiving wallet', () async {
      await expectLater(insertTransfer({'to_wallet_id': null}), _violatesCheck);
    });

    test('refuse a transfer to the same wallet', () async {
      await expectLater(
        insertTransfer({'to_wallet_id': 'cash'}),
        _violatesCheck,
      );
    });

    for (final date in ['2026-1-5', '2026-02-30', '2026-12-25 10:00', '']) {
      test('refuse the date "$date"', () async {
        await expectLater(insertExpense({'date': date}), _violatesCheck);
      });
    }
  });

  group('wallets', () {
    test('accept a negative opening balance', () async {
      await insertWallet({'opening_balance': -kMaxMinor});
    });

    for (final balance in [kMaxMinor + 1, -kMaxMinor - 1]) {
      test('refuse the opening balance $balance', () async {
        await expectLater(
          insertWallet({'opening_balance': balance}),
          _violatesCheck,
        );
      });
    }

    test('are deleted only without transactions', () async {
      await insertWallet({'id': 'unused'});
      await insertTransfer({});
      await expectLater(delete('wallets', 'cash'), _violatesForeignKey);
      await expectLater(delete('wallets', 'bank'), _violatesForeignKey);
      await delete('wallets', 'unused');
    });
  });

  group('categories', () {
    test('refuse an unknown type', () async {
      await expectLater(insertCategory({'type': 'transfer'}), _violatesCheck);
    });

    test('have either a name or a translation key', () async {
      await insertCategory({'id': '1', 'name': null, 'name_key': 'dining'});
      await expectLater(insertCategory({'name': null}), _violatesCheck);
      await expectLater(insertCategory({'name_key': 'dining'}), _violatesCheck);
    });

    test('are deleted only without transactions', () async {
      await insertExpense({});
      await expectLater(delete('categories', 'food'), _violatesForeignKey);
      await delete('categories', 'pay');
    });

    test('keep their type while they have transactions', () async {
      await insertExpense({});
      await expectLater(
        db.customStatement(
          "UPDATE categories SET type = 'income' WHERE id = 'food'",
        ),
        _violatesForeignKey,
      );
    });
  });

  group('budgets', () {
    test('accept a general one and one for each category', () async {
      await insertCategory({'id': 'car'});
      await insertBudget({'id': '1'});
      await insertBudget({'id': '2', 'category_id': 'food'});
      await insertBudget({'id': '3', 'category_id': 'car'});
    });

    test('refuse a second general budget', () async {
      await insertBudget({'id': '1'});
      await expectLater(insertBudget({'id': '2'}), _violatesUnique);
    });

    test('refuse a second budget for a category', () async {
      await insertBudget({'id': '1', 'category_id': 'food'});
      await expectLater(
        insertBudget({'id': '2', 'category_id': 'food'}),
        _violatesUnique,
      );
    });

    test('refuse an unknown category', () async {
      await expectLater(
        insertBudget({'category_id': 'x'}),
        _violatesForeignKey,
      );
    });

    for (final amount in [0, -1, kMaxMinor + 1]) {
      test('refuse the amount $amount', () async {
        await expectLater(insertBudget({'amount': amount}), _violatesCheck);
      });
    }

    test('refuse a start date in another format', () async {
      await expectLater(
        insertBudget({'start_date': '2026-1-5'}),
        _violatesCheck,
      );
    });
  });

  test('settings hold a single row', () async {
    await expectLater(insert('settings', {'id': 2}), _violatesCheck);
    await expectLater(insert('settings', {'id': 1}), _violatesPrimaryKey);
  });
}
