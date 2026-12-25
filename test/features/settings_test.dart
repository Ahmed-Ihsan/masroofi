import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/data/app_data_repository.dart';
import 'package:msrofy/data/db/database.dart' hide SettingsRow;
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/app_screen.dart';
import 'package:msrofy/ui/settings_row.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';

/// The whole page of the mockup.
const _tall = Size(390, 1084);

const _deleteAll = 'حذف كل البيانات';
const _locked = 'ثابتة بعد تسجيل البيانات';

Future<AppDatabase> _pump(
  WidgetTester t, {
  String location = '/settings',
  String lang = 'ar',
  Future<void> Function(AppDatabase) seed = seedDemo,
}) => pumpApp(t, location: location, lang: lang, size: _tall, seed: seed);

/// A new app after onboarding, with nothing in its wallet.
Future<void> _seedEmptyWallet(AppDatabase db) =>
    AppDataRepository(db).completeOnboarding(
      currency: currencyByCode('IQD'),
      wallet: const Wallet(
        id: 'cash',
        name: 'كاش',
        color: WalletColor.lime,
        openingBalance: 0,
        sortOrder: 0,
      ),
      today: demoToday,
    );

Future<AppSettings> _saved(WidgetTester t, AppDatabase db) async {
  late AppSettings settings;
  await pumpWork(
    t,
    SettingsRepository(db).load().then((saved) => settings = saved),
  );
  return settings;
}

Future<void> _tapText(WidgetTester t, String text) async {
  final finder = find.text(text).hitTestable();
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Finder _row(String label) => find.widgetWithText(SettingsRow, label);

SettingsRow _rowOf(WidgetTester t, String label) =>
    t.widget<SettingsRow>(_row(label));

BuildContext _page(WidgetTester t) => t.element(find.byType(AppScreen).last);

bool _isSelected(WidgetTester t, String text) =>
    t
        .getSemantics(find.text(text).hitTestable())
        .getSemanticsData()
        .flagsCollection
        .isSelected ==
    Tristate.isTrue;

/// The button at the end of the sheet.
AppButton _confirm(WidgetTester t, String label) =>
    t.widget<AppButton>(find.widgetWithText(AppButton, label));

/// Every text on the page and in the sheet over it.
String _allText(WidgetTester t) => [
  for (final text in t.widgetList<RichText>(
    find.byType(RichText, skipOffstage: false),
  ))
    text.text.toPlainText(),
].join('\n');

void main() {
  group('the theme', () {
    testWidgets('changes at once, and stays after a restart', (t) async {
      final semantics = t.ensureSemantics();
      final db = await _pump(t);
      Brightness shown() => Theme.of(_page(t)).brightness;
      expect(shown(), Brightness.dark);
      expect(_isSelected(t, 'حسب النظام'), isTrue);

      await _tapText(t, 'فاتح');
      expect(shown(), Brightness.light);
      expect(_isSelected(t, 'فاتح'), isTrue);
      expect(_isSelected(t, 'حسب النظام'), isFalse);

      await pumpApp(t, reopen: db, location: '/settings', size: _tall);
      expect(shown(), Brightness.light);
      expect(_isSelected(t, 'فاتح'), isTrue);

      await _tapText(t, 'حسب النظام');
      expect(shown(), Brightness.dark);
      semantics.dispose();
    });
  });

  group('the language', () {
    testWidgets('changes at once, and stays after a restart', (t) async {
      final db = await _pump(t);
      TextDirection direction() => Directionality.of(_page(t));
      expect(_rowOf(t, 'اللغة').value, 'العربية');

      await _tapText(t, 'اللغة');
      await _tapText(t, 'English');
      expect(find.text('Settings'), findsOneWidget);
      expect(_rowOf(t, 'Language').value, 'English');
      expect(direction(), TextDirection.ltr);

      await pumpApp(t, reopen: db, location: '/settings', size: _tall);
      expect(find.text('Settings'), findsOneWidget);
      expect(direction(), TextDirection.ltr);
    });

    testWidgets('of the phone is marked before one is chosen', (t) async {
      final semantics = t.ensureSemantics();
      final db = await _pump(t, lang: 'en');
      await _tapText(t, 'Language');
      // The row under the sheet has the same text, but cannot be tapped.
      expect(_isSelected(t, 'English'), isTrue);
      expect(_isSelected(t, 'العربية'), isFalse);

      // Closing the sheet chooses nothing.
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      expect((await _saved(t, db)).language, isNull);
      semantics.dispose();
    });
  });

  testWidgets('the start of the week changes the groups of activity, and '
      'stays after a restart', (t) async {
    // 19 December 2026 is a Saturday, and 21 December a Monday.
    final db = await _pump(t);
    expect(_rowOf(t, 'بداية الأسبوع').value, 'السبت');

    await _tapText(t, 'بداية الأسبوع');
    await _tapText(t, 'الاثنين');
    expect(_rowOf(t, 'بداية الأسبوع').value, 'الاثنين');

    await pumpApp(t, reopen: db, location: '/settings', size: _tall);
    expect(_rowOf(t, 'بداية الأسبوع').value, 'الاثنين');

    await pumpApp(t, reopen: db, location: '/activity', size: _tall);
    await _tapText(t, 'أسبوعي');
    expect(find.textContaining('من 21 إلى 27'), findsOneWidget);
    expect(find.textContaining('من 19 إلى 25'), findsNothing);
  });

  group('the currency', () {
    testWidgets('is fixed once there is data', (t) async {
      await _pump(t);
      final row = _rowOf(t, 'العملة');
      expect((row.value, row.hint, row.onTap), ('دينار عراقي', _locked, null));
      await _tapText(t, 'العملة');
      expect(find.text('ابحث بالاسم أو الرمز'), findsNothing);
    });

    testWidgets('can be changed with an empty wallet', (t) async {
      final db = await _pump(t, seed: _seedEmptyWallet);
      expect(find.text(_locked), findsNothing);
      await _tapText(t, 'العملة');
      await t.enterText(find.byType(TextField), 'كويتي');
      await t.pumpAndSettle();
      await _tapText(t, 'دينار كويتي');

      expect(find.byType(TextField), findsNothing);
      expect(_rowOf(t, 'العملة').value, 'دينار كويتي');
      final saved = await _saved(t, db);
      expect((saved.currencyCode, saved.currencyDecimals), ('KWD', 3));
    });

    testWidgets('is fixed by the first transaction', (t) async {
      final db = await _pump(t, seed: _seedEmptyWallet);
      final now = DateTime.utc(2026, 12, 25);
      await pumpWork(
        t,
        TxnRepository(db).save(
          Txn(
            id: 'first',
            type: TxnType.income,
            amount: 1000,
            walletId: 'cash',
            categoryId: await _salaryId(t, db),
            date: demoToday,
            createdAt: now,
            updatedAt: now,
          ),
          today: demoToday,
        ),
      );
      expect(find.text(_locked), findsOneWidget);
    });
  });

  testWidgets('a choice that cannot be saved says so', (t) async {
    final db = await _pump(t);
    await pumpWork(
      t,
      db.customStatement(
        'CREATE TRIGGER full BEFORE UPDATE ON settings '
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      ),
    );
    await _tapText(t, 'فاتح');
    expect(t.takeException(), isNotNull);
    expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
    expect(Theme.of(_page(t)).brightness, Brightness.dark);
  });

  testWidgets('rows open their pages', (t) async {
    await _pump(t);
    for (final (label, path) in [
      ('الميزانيات', '/budgets'),
      ('الفئات', '/categories'),
      ('سياسة الخصوصية', '/privacy'),
    ]) {
      await _tapText(t, label);
      expect(appLocation(t), path);
      appRouter(t).pop();
      await t.pumpAndSettle();
      expect(appLocation(t), '/settings');
    }
  });

  testWidgets('the lock is off and cannot be turned on yet', (t) async {
    final semantics = t.ensureSemantics();
    await _pump(t);
    final flags = t
        .getSemantics(find.text('قفل التطبيق'))
        .getSemanticsData()
        .flagsCollection;
    expect(flags.isToggled, Tristate.isFalse);
    expect(flags.isEnabled, Tristate.isFalse);
    semantics.dispose();
  });

  testWidgets('the version is that of the installed app', (t) async {
    PackageInfo.setMockInitialValues(
      appName: '',
      packageName: '',
      version: '7.8.9',
      buildNumber: '42',
      buildSignature: '',
    );
    addTearDown(
      () => PackageInfo.setMockInitialValues(
        appName: '',
        packageName: '',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      ),
    );
    await _pump(t);
    expect(_rowOf(t, 'الإصدار').value, '7.8.9');
  });

  group('deleting all data', () {
    testWidgets('says how much there is', (t) async {
      await _pump(t);
      await _tapText(t, _deleteAll);
      expect(
        find.text(
          'سيُحذف من هذا الهاتف: 3 محافظ، و37 حركة، و5 ميزانيات. '
          'لا يمكن التراجع.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('says how much there is, in English', (t) async {
      await _pump(t, lang: 'en');
      await _tapText(t, 'Delete all data');
      expect(
        find.text(
          'This will be deleted from this phone: 3 wallets, 37 transactions '
          'and 5 budgets. This cannot be undone.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('leaves out what there is none of', (t) async {
      await _pump(t, seed: _seedEmptyWallet);
      await _tapText(t, _deleteAll);
      expect(
        find.text('سيُحذف من هذا الهاتف: محفظة واحدة. لا يمكن التراجع.'),
        findsOneWidget,
      );
    });

    testWidgets('counts again each time', (t) async {
      final db = await _pump(t);
      await _tapText(t, _deleteAll);
      await _tapText(t, 'إلغاء');
      expect(find.byType(TextField), findsNothing);
      await pumpWork(t, TxnRepository(db).delete('demo-0'));
      await _tapText(t, _deleteAll);
      expect(find.textContaining('36 حركة'), findsOneWidget);
    });

    for (final (lang, label, wrong, right) in [
      ('ar', _deleteAll, ['', 'حذ', 'delete', 'حذف كل'], ['حذف', ' حذف ']),
      (
        'en',
        'Delete all data',
        ['', 'delet', 'حذف'],
        ['delete', 'Delete', 'DELETE '],
      ),
    ]) {
      testWidgets('needs the word: $lang', (t) async {
        await _pump(t, lang: lang);
        await _tapText(t, label);
        Future<bool> isEnabledWith(String word) async {
          await t.enterText(find.byType(TextField), word);
          await t.pumpAndSettle();
          return _confirm(t, label).onTap != null;
        }

        for (final word in right) {
          expect(await isEnabledWith(word), isTrue, reason: '"$word"');
        }
        for (final word in wrong) {
          expect(await isEnabledWith(word), isFalse, reason: '"$word"');
        }
      });
    }

    testWidgets('goes to the welcome page and leaves nothing', (t) async {
      final db = await pumpApp(t, size: _tall, seed: seedDemo);
      appRouter(t).push<void>('/settings').ignore();
      await t.pumpAndSettle();
      await _tapText(t, _deleteAll);
      await t.enterText(find.byType(TextField), 'حذف');
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(AppButton, _deleteAll));
      await t.pumpAndSettle();

      expect(appLocation(t), '/welcome');
      expect(appRouter(t).canPop(), isFalse);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('ابدأ').hitTestable(), findsOneWidget);
      late DataCounts left;
      await pumpWork(
        t,
        AppDataRepository(db).counts().then((counts) => left = counts),
      );
      expect((left.wallets, left.txns, left.budgets), (0, 0, 0));
    });

    testWidgets('that fails keeps everything, and can be tried again', (
      t,
    ) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement(
          'CREATE TRIGGER stuck BEFORE DELETE ON wallets '
          "BEGIN SELECT RAISE(ABORT, 'stuck'); END",
        ),
      );
      await _tapText(t, _deleteAll);
      await t.enterText(find.byType(TextField), 'حذف');
      await t.pumpAndSettle();
      final button = find.widgetWithText(AppButton, _deleteAll);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(t.takeException(), isNotNull);
      expect(find.text('تعذّر الحذف. حاول مرة أخرى.'), findsOneWidget);
      expect(appLocation(t), '/settings');

      await pumpWork(t, db.customStatement('DROP TRIGGER stuck'));
      await t.tap(button);
      await t.pumpAndSettle();
      expect(appLocation(t), '/welcome');
    });
  });

  for (final (lang, delete, backup) in [
    ('ar', _deleteAll, 'النسخ الاحتياطي'),
    ('en', 'Delete all data', 'Backup'),
  ]) {
    testWidgets('nothing mentions Drive or backups yet: $lang', (t) async {
      void check(String shown) {
        final text = _allText(t);
        expect(text, contains(shown));
        expect(text.toLowerCase(), isNot(contains('drive')));
        expect(text, isNot(contains(backup)));
      }

      await _pump(t, lang: lang);
      // The last row is there, so the whole page is.
      check('1.0.0');
      await _tapText(t, delete);
      check(lang == 'ar' ? 'سيُحذف' : 'will be deleted');
      await _pump(t, lang: lang, location: '/privacy');
      check(
        lang == 'ar'
            ? 'بياناتك على هاتفك فقط.'
            : 'Your data is on your phone only.',
      );
    });
  }

  screenMatrix('settings', location: '/settings', height: 1084, seed: seedDemo);
  screenMatrix(
    'settings_currency_open',
    location: '/settings',
    height: 1084,
    seed: _seedEmptyWallet,
    act: (t) => _open(t, ['العملة', 'Currency']),
  );
  screenMatrix(
    'settings_week',
    location: '/settings',
    seed: seedDemo,
    act: (t) => _open(t, ['بداية الأسبوع', 'Week starts on']),
  );
  screenMatrix(
    'delete_data',
    location: '/settings',
    seed: seedDemo,
    act: (t) async {
      final isArabic = await _open(t, [_deleteAll, 'Delete all data']);
      await t.enterText(find.byType(TextField), isArabic ? 'حذف' : 'delete');
    },
  );
  screenMatrix('privacy', location: '/privacy', seed: seedCurrency);
}

/// Opens the row with one of [labels], Arabic then English, from anywhere on
/// the page. True for the Arabic one.
Future<bool> _open(WidgetTester t, List<String> labels) async {
  final isArabic = Directionality.of(_page(t)) == TextDirection.rtl;
  final row = _row(isArabic ? labels.first : labels.last);
  await t.scrollUntilVisible(
    row,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await t.pumpAndSettle();
  await t.tap(row);
  await t.pumpAndSettle();
  return isArabic;
}

Future<String> _salaryId(WidgetTester t, AppDatabase db) async {
  late Map<String, String> ids;
  await pumpWork(t, categoryIds(db).then((all) => ids = all));
  return ids['salary']!;
}
