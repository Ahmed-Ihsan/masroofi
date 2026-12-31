import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/data/app_data_repository.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/budget_period.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late AppDataRepository data;

  const wallet = Wallet(
    id: 'cash',
    name: 'كاش',
    color: WalletColor.lime,
    openingBalance: 150000,
    sortOrder: 0,
  );

  setUp(() {
    db = testDb();
    data = AppDataRepository(db);
  });
  tearDown(() => db.close());

  Future<(int, int, int)> counts() async {
    final c = await data.counts();
    return (c.wallets, c.txns, c.budgets);
  }

  group('completeOnboarding', () {
    test('saves the currency, wallet and budget', () async {
      await data.completeOnboarding(
        currency: currencyByCode('KWD'),
        wallet: wallet,
        monthlyBudget: 1200000,
        today: demoToday,
      );
      final settings = await SettingsRepository(db).load();
      expect((settings.currencyCode, settings.currencyDecimals), ('KWD', 3));
      expect(await WalletRepository(db).watchAll().first, [wallet]);
      final budget = (await BudgetRepository(db).watchAll().first).single;
      expect(
        (budget.categoryId, budget.amount, budget.startDate),
        (null, 1200000, demoToday),
      );
    });

    test('works without a budget', () async {
      await data.completeOnboarding(
        currency: currencyByCode('IQD'),
        wallet: wallet,
        today: demoToday,
      );
      expect(await counts(), (1, 0, 0));
    });

    test('changes nothing when a part fails', () async {
      final existing = wallet.copyWith(name: 'Old', openingBalance: 0);
      await WalletRepository(db).save(existing);
      await expectLater(
        data.completeOnboarding(
          currency: currencyByCode('IQD'),
          wallet: wallet,
          monthlyBudget: 1200000,
          today: demoToday,
        ),
        throwsA(isA<SqliteException>()),
      );
      expect((await SettingsRepository(db).load()).currencyCode, isNull);
      expect(await WalletRepository(db).watchAll().first, [existing]);
      expect(await counts(), (1, 0, 0));
    });
  });

  test('counts everything the user added', () async {
    await seedDemo(db);
    // 28 expenses and 4 others in December, 5 in November.
    expect(await counts(), (3, 37, 5));
  });

  group('deleteAll', () {
    test('goes back to a new app, but keeps language and theme', () async {
      await seedDemo(db);
      final categories = CategoryRepository(db);
      final groceries = (await categories.watchAll().first).first;
      await categories.save(
        groceries.copyWith(nameKey: () => null, name: () => 'السوق'),
      );
      await SettingsRepository(db).update(
        (s) => s.copyWith(
          language: () => 'en',
          theme: AppThemeMode.dark,
          weekStart: WeekStart.monday,
          lockEnabled: true,
          budgetPeriod: () => BudgetPeriod(start: demoToday, days: 40),
        ),
      );

      await data.deleteAll();

      expect(await counts(), (0, 0, 0));
      final left = await categories.watchAll().first;
      expect(left, hasLength(17));
      expect(left.map((c) => c.nameKey), everyElement(isNotNull));
      expect(
        await SettingsRepository(db).load(),
        const AppSettings(language: 'en', theme: AppThemeMode.dark),
      );
    });

    test('updates what is on screen', () async {
      await seedDemo(db);
      final seen = <int>[];
      final subscription = TxnRepository(db)
          .watch()
          .listen((txns) => seen.add(txns.length));
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await data.deleteAll();
      await pumpEventQueue();
      expect(seen, [37, 0]);
    });

    test('leaves no trace in the file', () async {
      final folder = Directory.systemTemp.createTempSync('msrofy_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/msrofy.sqlite');
      final onDisk = AppDatabase(NativeDatabase.createInBackground(file));
      addTearDown(onDisk.close);
      await seedDemo(onDisk);

      bool contains(String text) => latin1
          .decode(file.readAsBytesSync())
          .contains(latin1.decode(utf8.encode(text)));
      expect(contains('إيجار الشقة'), isTrue);
      await AppDataRepository(onDisk).deleteAll();
      expect(contains('إيجار الشقة'), isFalse);
      expect(contains('الادخار'), isFalse);
    });
  });
}
