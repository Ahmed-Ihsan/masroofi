import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';
import '../support/txns.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;

  setUp(() {
    db = testDb();
    settings = SettingsRepository(db);
  });
  tearDown(() => db.close());

  Future<void> addWallet({int balance = 0}) => WalletRepository(db).save(
    Wallet(
      id: 'cash',
      name: 'Cash',
      color: WalletColor.lime,
      openingBalance: balance,
      sortOrder: 0,
    ),
  );

  test('starts with the defaults', () async {
    expect(await settings.load(), const AppSettings());
  });

  test('update changes only what it is asked to', () async {
    await settings.setCurrency(currencyByCode('KWD'));
    await settings.update(
      (s) => s.copyWith(
        language: () => 'ar',
        theme: AppThemeMode.dark,
        weekStart: WeekStart.monday,
        lockEnabled: true,
      ),
    );
    await settings.update((s) => s.copyWith(language: () => null));
    const expected = AppSettings(
      currencyCode: 'KWD',
      currencyDecimals: 3,
      theme: AppThemeMode.dark,
      weekStart: WeekStart.monday,
      lockEnabled: true,
    );
    expect(await settings.load(), expected);
    expect(await settings.watch().first, expected);
  });

  test('update cannot change the currency', () async {
    await settings.setCurrency(currencyByCode('IQD'));
    for (final change in <AppSettings Function(AppSettings)>[
      (s) => s.copyWith(currencyCode: () => 'USD'),
      (s) => s.copyWith(currencyDecimals: 2),
    ]) {
      await expectLater(settings.update(change), throwsArgumentError);
    }
    expect((await settings.load()).currencyCode, 'IQD');
  });

  group('currency', () {
    Future<void> expectLocked(bool locked) async {
      expect(await settings.watchCanChangeCurrency().first, !locked);
      final change = settings.setCurrency(currencyByCode('USD'));
      if (locked) {
        await expectLater(change, throwsA(isA<CurrencyLockedException>()));
        expect((await settings.load()).currencyCode, isNull);
      } else {
        await change;
        final saved = await settings.load();
        expect((saved.currencyCode, saved.currencyDecimals), ('USD', 2));
      }
    }

    test('is open with an empty wallet', () async {
      await addWallet();
      await expectLocked(false);
    });

    test('is locked by an opening balance, even below zero', () async {
      await addWallet(balance: -1);
      await expectLocked(true);
    });

    test('is locked by a budget', () async {
      await BudgetRepository(db).setAmount(amount: 500, today: demoToday);
      await expectLocked(true);
    });

    test('is locked by a transaction, as soon as it is saved', () async {
      await addWallet();
      final seen = <bool>[];
      final subscription = settings.watchCanChangeCurrency().listen(seen.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await TxnRepository(db).save(
        txn('t', category: (await categoryIds(db))['groceries']),
        today: demoToday,
      );
      await pumpEventQueue();
      expect(seen, [true, false]);
      await expectLocked(true);
    });
  });
}
