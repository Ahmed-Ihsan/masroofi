import 'package:drift/drift.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/domain/models.dart';

/// The day shown in the design mockups.
final demoToday = LocalDate(2026, 12, 25);

/// December's spending in thousands, oldest first within each day.
const List<(int day, String category, double thousands, String? note)>
_december = [
  (1, 'housing', 350, 'إيجار الشقة'),
  (2, 'dining', 18, null),
  (3, 'transport', 42, null),
  (4, 'dining', 12, null),
  (5, 'dining', 5.5, null),
  (5, 'groceries', 25.5, null),
  (6, 'dining', 9, null),
  (7, 'dining', 26, null),
  (8, 'groceries', 15, null),
  (9, 'bills', 75, null),
  (10, 'dining', 11, null),
  (11, 'groceries', 34, null),
  (12, 'shopping', 22, null),
  (14, 'dining', 19, null),
  (15, 'groceries', 40, null),
  (16, 'shopping', 8, null),
  (17, 'groceries', 28, null),
  (18, 'transport', 35, null),
  (19, 'dining', 14, null),
  (20, 'health', 45, null),
  (21, 'groceries', 17, null),
  (22, 'groceries', 21, null),
  (23, 'transport', 7, null),
  (23, 'groceries', 15, 'خضار وفواكه'),
  (24, 'dining', 7, 'غداء'),
  (24, 'groceries', 19, 'سوبرماركت'),
  (25, 'transport', 8, null),
  (25, 'dining', 4.5, 'قهوة الصباح'),
];

/// Cash pays on all other days.
const _salaryDays = {1, 6, 8, 9, 11, 12, 15, 16, 17, 20, 21, 22};

/// The ids of the built-in categories by name key.
Future<Map<String, String>> categoryIds(AppDatabase db) async => {
  for (final row in await db.select(db.categories).get()) ?row.nameKey: row.id,
};

/// Fills [db] with the data of the mockups, where today is [demoToday].
///
/// Writes rows directly, so it can test the repositories. Transactions are
/// created before 05:00 UTC, so one added by a test at noon is the newest.
Future<void> seedDemo(AppDatabase db) async {
  final categories = await categoryIds(db);
  var txnCount = 0;

  TransactionsCompanion txn(
    LocalDate date,
    int minute,
    TxnType type,
    int amount,
    String wallet, {
    String? toWallet,
    String? category,
    String? note,
  }) {
    final createdAt = DateTime.utc(date.year, date.month, date.day, 4, minute);
    return TransactionsCompanion.insert(
      id: 'demo-${txnCount++}',
      type: type,
      amount: amount,
      walletId: wallet,
      toWalletId: Value(toWallet),
      categoryId: Value(category == null ? null : categories[category]!),
      date: date,
      note: Value(note),
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  LocalDate november(int day) => LocalDate(2026, 11, day);
  LocalDate december(int day) => LocalDate(2026, 12, day);

  final txns = [
    // Income equals spending, so November leaves the balance unchanged.
    txn(november(1), 0, TxnType.income, 1060000, 'salary', category: 'salary'),
    for (final (day, category, amount) in const [
      (1, 'housing', 350000),
      (10, 'groceries', 300000),
      (15, 'dining', 160000),
      (25, 'shopping', 250000),
    ])
      txn(
        november(day),
        1,
        TxnType.expense,
        amount,
        'salary',
        category: category,
      ),

    for (final (index, (day, category, thousands, note)) in _december.indexed)
      txn(
        december(day),
        10 + index,
        TxnType.expense,
        (thousands * 1000).round(),
        _salaryDays.contains(day) ? 'salary' : 'cash',
        category: category,
        note: note,
      ),
    txn(
      december(1),
      50,
      TxnType.income,
      1600000,
      'salary',
      category: 'salary',
      note: 'راتب ديسمبر',
    ),
    txn(december(23), 0, TxnType.transfer, 250000, 'salary', toWallet: 'cash'),
    txn(
      december(23),
      50,
      TxnType.transfer,
      200000,
      'salary',
      toWallet: 'savings',
    ),
    txn(
      december(23),
      55,
      TxnType.income,
      250000,
      'salary',
      category: 'freelance',
    ),
  ];

  await db.batch((batch) {
    batch.update(
      db.settings,
      const SettingsCompanion(
        currencyCode: Value('IQD'),
        currencyDecimals: Value(0),
      ),
    );
    batch.insertAll(db.wallets, [
      for (final (index, (id, name, color, balance)) in const [
        ('cash', 'كاش', WalletColor.lime, 205000),
        ('salary', 'الراتب', WalletColor.sky, 6000),
        ('savings', 'الادخار', WalletColor.coal, 1250000),
      ].indexed)
        WalletsCompanion.insert(
          id: id,
          name: name,
          color: color,
          openingBalance: balance,
          sortOrder: index,
        ),
    ]);
    batch.insertAll(db.transactions, txns);
    batch.insertAll(db.budgets, [
      for (final (category, amount) in const [
        (null, 1200000),
        ('dining', 120000),
        ('groceries', 250000),
        ('bills', 90000),
        ('transport', 150000),
      ])
        BudgetsCompanion.insert(
          id: 'budget-${category ?? 'general'}',
          categoryId: Value(category == null ? null : categories[category]!),
          amount: amount,
          startDate: november(1),
        ),
    ]);
  });
}
