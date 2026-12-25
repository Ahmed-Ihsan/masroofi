import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/app_data_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/money_field.dart';
import 'package:msrofy/ui/wallet_card.dart';

import '../support/pump_app.dart';

final _nameField = find.byType(TextField).at(0);

/// The amount on the page in front, also when it is scrolled out of view.
final _amountField = find
    .descendant(
      of: find.byType(MoneyField, skipOffstage: false),
      matching: find.byType(TextField, skipOffstage: false),
      skipOffstage: false,
    )
    .last;

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

Future<void> _type(WidgetTester t, Finder field, String text) async {
  await t.ensureVisible(field);
  await t.pumpAndSettle();
  await t.enterText(field, text);
  await t.pumpAndSettle();
}

Future<void> _back(WidgetTester t) async {
  await t.tap(find.bySemanticsLabel('رجوع'));
  await t.pumpAndSettle();
}

/// From the first page to the wallet, with [currency].
Future<void> _openWallet(WidgetTester t, {String? currency}) async {
  await _tap(t, 'ابدأ');
  if (currency != null) await _tap(t, currency);
  await _tap(t, 'التالي');
}

Future<void> _openBudget(WidgetTester t) async {
  await _openWallet(t);
  await _tap(t, 'التالي');
}

bool _isEnabled(WidgetTester t, String button) =>
    t.widget<AppButton>(find.widgetWithText(AppButton, button)).onTap != null;

Finder _onCard(String text) => find.descendant(
  of: find.byType(WalletCard),
  matching: find.textContaining(text, findRichText: true),
);

Finder _perDay(String amount) =>
    find.text('يعني تقريبًا ${ltrIsolate(amount)} في اليوم');

ProviderContainer _container(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(MsrofyApp)));

/// Reads from the database of the running app.
Future<T> _read<T>(WidgetTester t, Future<T> query) async {
  late T result;
  await pumpWork(t, query.then((value) => result = value));
  return result;
}

typedef _Saved = ({
  AppSettings settings,
  List<WalletRow> wallets,
  List<BudgetRow> budgets,
});

Future<_Saved> _saved(WidgetTester t, AppDatabase db) => _read(t, () async {
  return (
    settings: await SettingsRepository(db).load(),
    wallets: await db.select(db.wallets).get(),
    budgets: await db.select(db.budgets).get(),
  );
}());

void main() {
  group('the whole way', () {
    testWidgets('saves the currency, the wallet and the budget', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _tap(t, 'ابدأ');
      expect(appLocation(t), '/welcome/currency');
      expect(find.text('مقترحة لك'), findsOneWidget);

      await _tap(t, 'التالي');
      expect(appLocation(t), '/welcome/wallet');
      expect(t.widget<TextField>(_nameField).controller!.text, 'كاش');
      await _type(t, _amountField, '150000');
      await t.tap(find.bySemanticsLabel('سماوي'));
      await _tap(t, 'التالي');
      expect(appLocation(t), '/welcome/budget');

      await _type(t, _amountField, '1200000');
      await _tap(t, 'ابدأ الاستخدام');
      expect(appLocation(t), '/');
      expect(appRouter(t).canPop(), isFalse);

      final saved = await _saved(t, db);
      expect(saved.settings.currencyCode, 'IQD');
      expect(saved.settings.currencyDecimals, 0);
      final wallet = saved.wallets.single;
      expect(wallet.name, 'كاش');
      expect(wallet.openingBalance, 150000);
      expect(wallet.color, WalletColor.sky);
      final budget = saved.budgets.single;
      expect(budget.categoryId, isNull);
      expect(budget.amount, 1200000);
      expect(budget.startDate, LocalDate(2026, 12, 25));
    });

    testWidgets('can skip the budget, whatever is typed in it', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openBudget(t);
      await _type(t, _amountField, '500');
      await _tap(t, 'تخطَّ الآن');
      expect(appLocation(t), '/');

      final saved = await _saved(t, db);
      expect(saved.wallets.single.openingBalance, 0);
      expect(saved.budgets, isEmpty);
    });

    testWidgets('saves nothing before the last step', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t);
      await _type(t, _amountField, '150000');
      await _tap(t, 'التالي');
      expect(appLocation(t), '/welcome/budget');

      final saved = await _saved(t, db);
      expect(saved.wallets, isEmpty);
      expect(saved.settings.currencyCode, isNull);
    });

    testWidgets('saves once when the last button is tapped twice', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openBudget(t);
      await t.tap(find.text('تخطَّ الآن'));
      await t.tap(find.text('تخطَّ الآن'));
      await t.pumpAndSettle();
      expect((await _saved(t, db)).wallets, hasLength(1));
    });

    testWidgets('stays open with a message when saving fails', (t) async {
      final db = await pumpApp(
        t,
        lang: 'ar-IQ',
        seed: (db) => db.customStatement(
          'CREATE TRIGGER fail BEFORE INSERT ON wallets '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        ),
      );
      await _openBudget(t);
      await _type(t, _amountField, '1200000');
      await _tap(t, 'ابدأ الاستخدام');
      expect(t.takeException(), isNotNull);
      expect(appLocation(t), '/welcome/budget');
      expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
      expect(find.text('1,200,000'), findsOneWidget);

      await pumpWork(t, db.customStatement('DROP TRIGGER fail'));
      await _tap(t, 'ابدأ الاستخدام');
      expect(appLocation(t), '/');
      expect((await _saved(t, db)).budgets, hasLength(1));
    });

    testWidgets('starts empty again after all data is deleted', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t, currency: 'ريال سعودي');
      await _type(t, _nameField, 'البنك');
      await _type(t, _amountField, '70');
      await _tap(t, 'التالي');
      await _tap(t, 'تخطَّ الآن');
      expect(appLocation(t), '/');

      await pumpWork(t, AppDataRepository(db).deleteAll());
      expect(appLocation(t), '/welcome');
      final draft = _container(t).read(onboardingDraftProvider);
      expect(draft.currency, isNull);
      expect(draft.walletName, isNull);
      expect(draft.walletBalance, 0);
    });
  });

  group('welcome', () {
    testWidgets('saves a chosen language at once', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      expect(find.text('ابدأ'), findsOneWidget);

      await _tap(t, 'English');
      expect(find.text('Get started'), findsOneWidget);
      expect((await _saved(t, db)).settings.language, 'en');

      await _tap(t, 'العربية');
      expect(find.text('ابدأ'), findsOneWidget);
      expect((await _saved(t, db)).settings.language, 'ar');
    });

    testWidgets('marks the language of the phone', (t) async {
      final semantics = t.ensureSemantics();
      await pumpApp(t, lang: 'en-US');
      expect(
        t.getSemantics(find.text('English')),
        isSemantics(isButton: true, isSelected: true),
      );
      expect(
        t.getSemantics(find.text('العربية')),
        isSemantics(isButton: true, isSelected: false),
      );
      semantics.dispose();
    });

    testWidgets('does not scroll when it fits', (t) async {
      await pumpApp(t);
      final position = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, 0);
    });

    testWidgets('does not offer a backup, which comes in phase 2', (t) async {
      await pumpApp(t);
      expect(find.textContaining('نسخة احتياطية'), findsNothing);
      await _tap(t, 'English');
      expect(find.textContaining('backup'), findsNothing);
    });
  });

  group('the first wallet', () {
    testWidgets('is shown on a card as it is typed', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t, currency: 'ريال سعودي');
      expect(_onCard('كاش'), findsOneWidget);
      expect(_onCard('ر.س'), findsOneWidget);

      await _type(t, _nameField, 'البنك');
      await _type(t, _amountField, '1500.25');
      expect(_onCard('البنك'), findsOneWidget);
      expect(_onCard('1,500.25'), findsOneWidget);
      expect((await _saved(t, db)).settings.currencyCode, isNull);
    });

    testWidgets('is kept when going back to the currency', (t) async {
      await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t);
      await _type(t, _nameField, 'البنك');
      await _type(t, _amountField, '150000');
      await _back(t);
      expect(appLocation(t), '/welcome/currency');

      await _tap(t, 'التالي');
      expect(find.widgetWithText(TextField, 'البنك'), findsOneWidget);
      expect(find.widgetWithText(TextField, '150,000'), findsOneWidget);
    });

    testWidgets('keeps the typed amount in another currency', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t);
      await _type(t, _amountField, '-150000');
      await _back(t);
      await _tap(t, 'دينار كويتي');
      await _tap(t, 'التالي');
      expect(_onCard('150,000'), findsOneWidget);
      expect(_onCard('د.ك'), findsOneWidget);

      await _tap(t, 'التالي');
      await _tap(t, 'تخطَّ الآن');
      expect((await _saved(t, db)).wallets.single.openingBalance, -150000000);
    });

    testWidgets('takes the decimals of the currency', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t, currency: 'دينار كويتي');
      await _type(t, _amountField, '1.5');
      await _tap(t, 'التالي');
      await _tap(t, 'تخطَّ الآن');

      final saved = await _saved(t, db);
      expect(saved.settings.currencyDecimals, 3);
      expect(saved.wallets.single.openingBalance, 1500);
    });

    testWidgets('needs a name', (t) async {
      final db = await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t);
      expect(_isEnabled(t, 'التالي'), isTrue);
      await _type(t, _nameField, '');
      expect(_isEnabled(t, 'التالي'), isFalse);
      await _type(t, _nameField, '   ');
      expect(_isEnabled(t, 'التالي'), isFalse);

      await _type(t, _nameField, ' البنك ');
      await _tap(t, 'التالي');
      await _tap(t, 'تخطَّ الآن');
      expect((await _saved(t, db)).wallets.single.name, 'البنك');
    });

    testWidgets('needs a valid balance, and none is 0', (t) async {
      await pumpApp(t, lang: 'ar-IQ');
      await _openWallet(t);
      await _type(t, _amountField, '1,5');
      expect(find.text('اكتب مبلغًا صحيحًا'), findsOneWidget);
      expect(_isEnabled(t, 'التالي'), isFalse);

      await _type(t, _amountField, '');
      expect(_isEnabled(t, 'التالي'), isTrue);
      expect(_onCard(ltrIsolate('0')), findsOneWidget);
    });
  });

  group('the budget', () {
    testWidgets('shows the share of a day as it is typed', (t) async {
      await pumpApp(t, lang: 'ar-IQ');
      await _openBudget(t);
      expect(find.textContaining('يعني تقريبًا'), findsNothing);
      await _type(t, _amountField, '1200000');
      expect(_perDay('38,709'), findsOneWidget);
      await _type(t, _amountField, '310000');
      expect(_perDay('10,000'), findsOneWidget);
    });

    testWidgets('cannot be empty, 0 or unreadable', (t) async {
      await pumpApp(t, lang: 'ar-IQ');
      await _openBudget(t);
      for (final text in ['', '0', '1,5']) {
        await _type(t, _amountField, text);
        expect(_isEnabled(t, 'ابدأ الاستخدام'), isFalse, reason: '"$text"');
        expect(find.textContaining('يعني تقريبًا'), findsNothing);
      }
      await _type(t, _amountField, '1');
      expect(_isEnabled(t, 'ابدأ الاستخدام'), isTrue);
    });

    testWidgets('sends back to the currency when none is chosen', (t) async {
      final db = await pumpApp(t, location: '/welcome/budget');
      await _tap(t, 'تخطَّ الآن');
      expect(appLocation(t), '/welcome/currency');
      expect((await _saved(t, db)).wallets, isEmpty);
    });
  });

  group('with the keyboard open on a small phone, text ×2', () {
    for (final (path, field) in [
      ('/welcome/currency', _nameField),
      ('/welcome/wallet', _amountField),
      ('/welcome/budget', _amountField),
    ]) {
      testWidgets('the field of $path stays in view', (t) async {
        await pumpApp(
          t,
          location: path,
          textScale: 2,
          size: const Size(360, 640),
        );
        await _type(t, field, '1');
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final page = t.getRect(find.byType(CustomScrollView));
        final input = t.getRect(
          find.descendant(of: field, matching: find.byType(EditableText)),
        );
        expect(input.top, greaterThanOrEqualTo(page.top));
        expect(input.bottom, lessThanOrEqualTo(page.bottom));
      });
    }
  });

  screenMatrix('welcome', location: '/welcome');
  screenMatrix(
    'onboarding_currency',
    region: 'IQ',
    location: '/welcome/currency',
  );
  screenMatrix(
    'onboarding_wallet',
    location: '/welcome/wallet',
    act: (t) async {
      _chooseIqd(t);
      await _type(t, _amountField, '150000');
      await _hideKeyboard(t);
    },
  );
  screenMatrix(
    'onboarding_budget',
    location: '/welcome/budget',
    act: (t) async {
      _chooseIqd(t);
      await _type(t, _amountField, '1200000');
      await _hideKeyboard(t);
    },
  );
}

void _chooseIqd(WidgetTester t) =>
    _container(t)
        .read(onboardingDraftProvider.notifier)
        .selectCurrency(currencyByCode('IQD'));

/// Takes the caret away, which is not in the mockups.
Future<void> _hideKeyboard(WidgetTester t) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
}
