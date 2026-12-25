import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/app/category_name.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/app/today.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/core/l10n/app_localizations.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';

/// Waits for the first value of [provider]. Without a listener, a stream
/// provider is paused and never gets one.
Future<T> firstValue<T>(ProviderContainer c, StreamProvider<T> provider) {
  c.listen(provider, (_, _) {});
  return c.read(provider.future);
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = testDb();
    addTearDown(db.close);
  });

  ProviderContainer container({
    AppSettings initial = const AppSettings(),
    DateTime Function()? now,
  }) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(initial),
        if (now != null) nowProvider.overrideWithValue(now),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('activeCurrencyProvider', () {
    test(
      'is the draft currency before one is saved, then the saved one',
      () async {
        final c = container();
        c.listen(activeCurrencyProvider, (_, _) {});
        await firstValue(c, settingsProvider);
        expect(c.read(activeCurrencyProvider), isNull);

        c
            .read(onboardingDraftProvider.notifier)
            .update((d) => d.copyWith(currency: () => currencyByCode('KWD')));
        expect(c.read(activeCurrencyProvider), (code: 'KWD', decimals: 3));

        await c
            .read(settingsRepositoryProvider)
            .setCurrency(currencyByCode('SAR'));
        await pumpEventQueue();
        expect(c.read(activeCurrencyProvider), (code: 'SAR', decimals: 2));
      },
    );

    test('uses the loaded settings before the database answers', () {
      final c = container(
        initial: const AppSettings(currencyCode: 'USD', currencyDecimals: 2),
      );
      expect(c.read(activeCurrencyProvider), (code: 'USD', decimals: 2));
    });
  });

  group('another currency in onboarding keeps the typed balance', () {
    for (final (from, balance, to, expected) in [
      ('IQD', 150000, 'KWD', 150000000),
      ('KWD', 1500, 'SAR', 150),
      ('KWD', -1500, 'SAR', -150),
      ('KWD', 2000, 'IQD', 2),
      ('SAR', 150, 'USD', 150),
      // 1.255 and 1.5 cannot be written there, and the last is too large.
      ('KWD', 1255, 'SAR', 0),
      ('KWD', 1500, 'IQD', 0),
      ('IQD', 999999999999, 'KWD', 0),
    ]) {
      test('$balance $from is $expected $to', () {
        final c = container();
        c.read(onboardingDraftProvider.notifier)
          ..selectCurrency(currencyByCode(from))
          ..update((d) => d.copyWith(walletBalance: balance))
          ..selectCurrency(currencyByCode(to));
        expect(c.read(onboardingDraftProvider).walletBalance, expected);
      });
    }
  });

  test('edits are stamped with the app clock', () async {
    await seedDemo(db);
    final now = DateTime(2030, 1, 2, 3, 4);
    final c = container(now: () => now);
    final txns = c.read(txnRepositoryProvider);
    final txn = (await txns.watch(limit: 1).first).single;

    await txns.save(txn.copyWith(amount: 5000), today: LocalDate(2026, 12, 25));

    final saved = (await txns.watch(limit: 1).first).single;
    expect(saved.updatedAt.isAtSameMomentAs(now), isTrue);
  });

  test('lists follow the database', () async {
    await seedDemo(db);
    final c = container();
    expect(await firstValue(c, walletsProvider), hasLength(3));
    expect(
      (await firstValue(c, balancesProvider)).values.fold(0, (a, b) => a + b),
      2378500,
    );
    expect(await firstValue(c, categoriesProvider), hasLength(17));
    expect(await firstValue(c, budgetsProvider), hasLength(5));
  });

  group('categoryName', () {
    for (final language in ['ar', 'en']) {
      test('translates every built-in category to $language', () async {
        final l = lookupAppLocalizations(Locale(language));
        final categories = await firstValue(container(), categoriesProvider);
        final script = RegExp(language == 'ar' ? '[ء-ي]' : '[A-Z]');
        for (final category in categories) {
          expect(categoryName(category, l), matches(script));
        }
      });
    }

    test('keeps the name typed by the user', () {
      const renamed = TxnCategory(
        id: 'c',
        name: 'قهوة',
        type: CategoryType.expense,
        icon: 'coffee',
        color: CategoryColor.green,
        sortOrder: 0,
      );
      final en = lookupAppLocalizations(const Locale('en'));
      expect(categoryName(renamed, en), 'قهوة');
    });
  });
}
