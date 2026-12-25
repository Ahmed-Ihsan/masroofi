import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/domain/models.dart';

import '../support/test_db.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDb());
  tearDown(() => db.close());

  Future<List<CategoryRow>> categories(CategoryType type) =>
      (db.select(db.categories)
            ..where((c) => c.type.equalsValue(type))
            ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .get();

  test('seeds 12 expense and 5 income categories in order', () async {
    (String?, String, CategoryColor) look(CategoryRow c) =>
        (c.nameKey, c.icon, c.color);

    final expense = await categories(CategoryType.expense);
    expect(expense.map(look), [
      ('groceries', 'cart', CategoryColor.orange),
      ('dining', 'food', CategoryColor.aqua),
      ('transport', 'car', CategoryColor.yellow),
      ('housing', 'house2', CategoryColor.blue),
      ('bills', 'bill', CategoryColor.pink),
      ('health', 'health', CategoryColor.red),
      ('shopping', 'bag', CategoryColor.violet),
      ('education', 'book', CategoryColor.green),
      ('fun', 'game', CategoryColor.blue),
      ('family', 'gift', CategoryColor.pink),
      ('subscriptions', 'repeat', CategoryColor.violet),
      ('other', 'dots', CategoryColor.gray),
    ]);

    final income = await categories(CategoryType.income);
    expect(income.map(look), [
      ('salary', 'salary', CategoryColor.green),
      ('freelance', 'laptop', CategoryColor.aqua),
      ('giftIncome', 'gift', CategoryColor.pink),
      ('refund', 'restore', CategoryColor.blue),
      ('otherIncome', 'dots', CategoryColor.gray),
    ]);

    for (final list in [expense, income]) {
      expect(
        list.map((c) => c.sortOrder),
        List.generate(list.length, (i) => i),
      );
      expect(list.map((c) => c.name), everyElement(isNull));
      expect(list.map((c) => c.archived), everyElement(isFalse));
    }
    final uuidV4 = matches(
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'),
    );
    final ids = [...expense, ...income].map((c) => c.id).toSet();
    expect(ids, hasLength(17));
    expect(ids, everyElement(uuidV4));
  });

  test('starts with the default settings and no other data', () async {
    const defaults = AppSettings();
    final row = await db.select(db.settings).getSingle();
    expect(row.currencyCode, defaults.currencyCode);
    expect(row.currencyDecimals, defaults.currencyDecimals);
    expect(row.language, defaults.language);
    expect(row.theme, defaults.theme);
    expect(row.weekStart, defaults.weekStart);
    expect(row.lockEnabled, defaults.lockEnabled);

    expect(await db.select(db.wallets).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.budgets).get(), isEmpty);
  });

  test(
    'stores days as text, times in UTC milliseconds and enum names',
    () async {
      final category = (await categories(CategoryType.expense)).first;
      final createdAt = DateTime.utc(2026, 12, 25, 21, 30, 5, 123);
      await db
          .into(db.wallets)
          .insert(
            WalletsCompanion.insert(
              id: 'cash',
              name: 'Cash',
              color: WalletColor.lime,
              openingBalance: 0,
              sortOrder: 0,
            ),
          );
      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: 't',
              type: TxnType.expense,
              amount: 1000,
              walletId: 'cash',
              categoryId: Value(category.id),
              date: LocalDate(2026, 1, 5),
              createdAt: createdAt.toLocal(),
              updatedAt: createdAt,
            ),
          );

      final raw = await db
          .customSelect('SELECT * FROM transactions')
          .getSingle();
      expect(raw.data['type'], 'expense');
      expect(raw.data['date'], '2026-01-05');
      expect(raw.data['created_at'], createdAt.millisecondsSinceEpoch);

      final row = await db.select(db.transactions).getSingle();
      expect(row.date, LocalDate(2026, 1, 5));
      expect(row.createdAt, createdAt);
      expect(row.updatedAt, createdAt);
    },
  );
}
