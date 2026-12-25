import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/daily_allowance.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';

/// The repositories give the figures printed in the design mockups.
void main() {
  late AppDatabase db;
  late TxnRepository txns;
  final december = DateRange(LocalDate(2026, 12, 1), LocalDate(2026, 12, 31));

  setUp(() async {
    db = testDb();
    txns = TxnRepository(db);
    await seedDemo(db);
  });
  tearDown(() => db.close());

  test('wallet balances', () async {
    expect(await WalletRepository(db).watchBalances().first, {
      'cash': 186500,
      'salary': 742000,
      'savings': 1450000,
    });
  });

  test('spending by wallet', () async {
    expect(await txns.watchSpentByWallet(december).first, {
      'cash': 268500,
      'salary': 664000,
    });
  });

  test('spending by category', () async {
    final keys = {
      for (final MapEntry(:key, :value) in (await categoryIds(db)).entries)
        value: key,
    };
    final spent = await txns.watchSpentByCategory(december).first;
    expect(spent.map((id, amount) => MapEntry(keys[id], amount)), {
      'groceries': 214500,
      'dining': 126000,
      'transport': 92000,
      'housing': 350000,
      'bills': 75000,
      'health': 45000,
      'shopping': 30000,
    });
  });

  test('income and spending of the month, without transfers', () async {
    final month = await txns.watchTotals(december).first;
    expect((month.inflow, month.outflow), (1850000, 932500));
  });

  test('money in and out of one wallet, with transfers', () async {
    final salary = await txns.watchTotals(december, walletId: 'salary').first;
    expect((salary.inflow, salary.outflow), (1850000, 1114000));
  });

  test('spending of the first 25 days of November', () async {
    final range = DateRange(LocalDate(2026, 11, 1), LocalDate(2026, 11, 25));
    expect((await txns.watchTotals(range).first).outflow, 1060000);
  });

  test('today\'s allowance', () async {
    final budgets = await BudgetRepository(db).watchAll().first;
    final allowance = dailyAllowance(
      general: budgets.singleWhere((b) => b.categoryId == null),
      spentByDay: await txns.watchSpentByDay(december).first,
      today: demoToday,
    )!;
    expect(allowance.headline, 27500);
    expect(allowance.monthRemaining, 267500);
  });

  test('the last five transactions', () async {
    final latest = await txns.watch(limit: 5).first;
    expect(latest.map((t) => (t.amount, t.note)), [
      (4500, 'قهوة الصباح'),
      (8000, null),
      (19000, 'سوبرماركت'),
      (7000, 'غداء'),
      (250000, null),
    ]);
  });
}
