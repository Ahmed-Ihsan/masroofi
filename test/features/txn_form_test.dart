import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/category_disk.dart';
import 'package:msrofy/ui/number_pad.dart';
import 'package:msrofy/ui/pressable.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/usable.dart';

/// "قهوة الصباح": 4,500 for dining from cash, today.
const _coffee = 'demo-32';

/// 200,000 from salary to savings on 23 December.
const _transfer = 'demo-35';

Future<void> _open(WidgetTester t, String location) async {
  appRouter(t).push(location).ignore();
  await t.pumpAndSettle();
}

/// Starts on the settings page, and opens [location] over it.
Future<AppDatabase> _pumpForm(
  WidgetTester t, {
  String location = '/txn/new',
  Future<void> Function(AppDatabase) seed = seedDemo,
  DateTime Function()? clock,
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  final db = await pumpApp(
    t,
    seed: seed,
    clock: clock,
    textScale: textScale,
    size: size,
  );
  await _open(t, '/settings');
  await _open(t, location);
  return db;
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // Further down on a small screen, where it is not built yet.
    await t.scrollUntilVisible(
      finder,
      80,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String text) => _tap(t, find.text(text));

/// Types on the pad, one key for each character.
Future<void> _type(WidgetTester t, String keys) async {
  for (final key in keys.split('')) {
    await t.tap(
      find.descendant(of: find.byType(NumberPad), matching: find.text(key)),
    );
    await t.pump();
  }
  await t.pumpAndSettle();
}

/// The large amount, with its currency.
Finder _amount(String digits, [String currency = 'د.ع']) =>
    find.text('${ltrIsolate(digits)}\u00A0$currency', findRichText: true);

AppButton _saveButton(WidgetTester t) => t.widget<AppButton>(
  find.byWidgetPredicate((w) => w is AppButton && w.label.startsWith('حفظ')),
);

bool _canSave(WidgetTester t) => _saveButton(t).onTap != null;

bool _isSelected(WidgetTester t, String label) =>
    t
        .widget<Pressable>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Pressable))
              .first,
        )
        .selected ??
    false;

/// Taps a button of the date picker or a dialog.
Future<void> _confirmDate(WidgetTester t) => _tapText(
  t,
  MaterialLocalizations.of(t.element(find.byType(DatePickerDialog)))
      .okButtonLabel,
);

Finder _dayInPicker(String day) => find.descendant(
  of: find.byType(DatePickerDialog),
  matching: find.text(day),
);

Future<T> _read<T>(WidgetTester t, Future<T> query) async {
  late T result;
  await pumpWork(t, query.then((value) => result = value));
  return result;
}

Future<List<TxnRow>> _rows(WidgetTester t, AppDatabase db) =>
    _read(t, db.select(db.transactions).get());

/// The transactions that the demo data does not have.
Future<List<TxnRow>> _added(WidgetTester t, AppDatabase db) async => [
  for (final row in await _rows(t, db))
    if (!row.id.startsWith('demo-')) row,
];

Future<TxnRow> _row(WidgetTester t, AppDatabase db, String id) async =>
    (await _rows(t, db)).singleWhere((row) => row.id == id);

Future<Map<String, String>> _categories(WidgetTester t, AppDatabase db) =>
    _read(t, categoryIds(db));

/// A currency and [wallets], all empty.
Future<void> Function(AppDatabase) _seedWallets(
  List<String> wallets, {
  String currency = 'IQD',
}) => (db) async {
  await SettingsRepository(db).setCurrency(currencyByCode(currency));
  for (final (index, name) in wallets.indexed) {
    await WalletRepository(db).save(
      Wallet(
        id: name,
        name: name,
        color: WalletColor.values[index],
        openingBalance: 0,
        sortOrder: index,
      ),
    );
  }
};

Future<void> _failSaving(AppDatabase db) => db.customStatement(
  'CREATE TRIGGER fail BEFORE INSERT ON transactions '
  "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
);

void main() {
  group('a new transaction', () {
    testWidgets('is an expense of today from the last used wallet', (t) async {
      final db = await _pumpForm(t);
      expect(find.text('حركة جديدة'), findsOneWidget);
      expect(_amount('0'), findsOneWidget);
      await _type(t, '4500');
      expect(_amount('4,500'), findsOneWidget);
      await _tapText(t, 'مطاعم وقهوة');
      await _tapText(t, 'حفظ');

      expect(appLocation(t), '/settings');
      expect(find.text('تم الحفظ'), findsOneWidget);
      final row = (await _added(t, db)).single;
      expect(row.type, TxnType.expense);
      expect(row.amount, 4500);
      expect(row.walletId, 'cash');
      expect(row.toWalletId, isNull);
      expect(row.categoryId, (await _categories(t, db))['dining']);
      expect(row.date, demoToday);
      expect(row.note, isNull);
      expect(row.createdAt.toLocal(), DateTime(2026, 12, 25, 12));
    });

    testWidgets('can be saved only with an amount and a category', (t) async {
      await _pumpForm(t);
      expect(_canSave(t), isFalse);
      await _tapText(t, 'بقالة');
      expect(_canSave(t), isFalse, reason: 'no amount');
      await _type(t, '0');
      expect(_canSave(t), isFalse, reason: 'an amount of 0');
      await _type(t, '5');
      expect(_canSave(t), isTrue);
    });

    testWidgets('cannot be saved without a category', (t) async {
      await _pumpForm(t);
      await _type(t, '5');
      expect(_canSave(t), isFalse);
    });

    testWidgets('the last digit can be deleted', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t);
      await _type(t, '45');
      await _tap(t, find.bySemanticsLabel('مسح رقم'));
      expect(_amount('4'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('has 000 in dinars', (t) async {
      await _pumpForm(t);
      await _type(t, '7');
      await _tapText(t, '000');
      expect(_amount('7,000'), findsOneWidget);
      expect(find.text('.'), findsNothing);
    });

    testWidgets('has a point in dollars', (t) async {
      final db = await _pumpForm(
        t,
        seed: _seedWallets(['كاش'], currency: 'USD'),
      );
      expect(find.text('000'), findsNothing);
      await _type(t, '12.5');
      expect(_amount('12.5', r'$'), findsOneWidget);
      await _tapText(t, 'بقالة');
      await _tapText(t, 'حفظ');
      expect((await _rows(t, db)).single.amount, 1250);
    });

    testWidgets('changing the type clears the category, not the amount', (
      t,
    ) async {
      await _pumpForm(t);
      await _type(t, '4500');
      await _tapText(t, 'مطاعم وقهوة');
      expect(_canSave(t), isTrue);

      await _tapText(t, 'دخل');
      expect(find.text('مطاعم وقهوة'), findsNothing);
      expect(find.text('راتب'), findsOneWidget);
      expect(_isSelected(t, 'راتب'), isFalse);
      expect(_amount('4,500'), findsOneWidget);
      expect(_canSave(t), isFalse);

      await _tapText(t, 'مصروف');
      expect(_isSelected(t, 'مطاعم وقهوة'), isFalse);
    });

    testWidgets('saves income', (t) async {
      final db = await _pumpForm(t, location: '/txn/new?type=income');
      await _type(t, '900');
      await _tapText(t, 'راتب');
      await _tapText(t, 'حفظ');
      final row = (await _added(t, db)).single;
      expect(row.type, TxnType.income);
      expect(row.categoryId, (await _categories(t, db))['salary']);
    });

    testWidgets('takes the wallet of the address', (t) async {
      final db = await _pumpForm(t, location: '/txn/new?wallet=salary');
      expect(find.text('الراتب'), findsOneWidget);
      await _type(t, '5');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'حفظ');
      expect((await _added(t, db)).single.walletId, 'salary');
    });

    testWidgets('ignores an address that makes no sense', (t) async {
      await _pumpForm(t, location: '/txn/new?type=gift&wallet=gone');
      expect(_isSelected(t, 'مصروف'), isTrue);
      expect(find.text('كاش'), findsOneWidget);
    });

    testWidgets('can use another wallet and have a note', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '5');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'كاش');
      expect(find.text('الادخار'), findsOneWidget);
      await _tapText(t, 'الراتب');
      expect(find.text('كاش'), findsNothing);

      await _tapText(t, 'ملاحظة');
      await t.enterText(find.byType(TextField), '  خبز ');
      await _tap(t, find.text('حفظ').last);
      expect(find.text('خبز'), findsOneWidget);

      await _tapText(t, 'حفظ');
      final row = (await _added(t, db)).single;
      expect(row.walletId, 'salary');
      expect(row.note, 'خبز');
    });

    testWidgets('a note can be cleared, and closing its sheet keeps it', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t, location: '/txn/$_coffee');
      await _tapText(t, 'قهوة الصباح');
      await t.enterText(find.byType(TextField), 'شاي');
      await _tap(t, find.bySemanticsLabel('إغلاق').last);
      expect(find.text('قهوة الصباح'), findsOneWidget);

      await _tapText(t, 'قهوة الصباح');
      await t.enterText(find.byType(TextField), ' ');
      await _tap(t, find.text('حفظ').last);
      expect(find.text('ملاحظة'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('cannot be dated tomorrow', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '5');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'اليوم');
      await t.tap(_dayInPicker('26'), warnIfMissed: false);
      await t.pumpAndSettle();
      await _confirmDate(t);
      expect(find.text('اليوم'), findsOneWidget);

      await _tapText(t, 'اليوم');
      await _tap(t, _dayInPicker('20'));
      await _confirmDate(t);
      expect(find.text('20 ديسمبر'), findsOneWidget);
      await _tapText(t, 'حفظ');
      expect((await _added(t, db)).single.date, LocalDate(2026, 12, 20));
    });

    testWidgets('left open past midnight, it is dated the new day', (t) async {
      var now = DateTime(2026, 12, 25, 23, 59);
      final db = await _pumpForm(t, clock: () => now);
      await _type(t, '5');
      await _tapText(t, 'بقالة');
      now = DateTime(2026, 12, 26, 0, 1);
      await t.pump(const Duration(minutes: 2));
      await t.pumpAndSettle();
      expect(find.text('اليوم'), findsOneWidget);
      expect(_amount('5'), findsOneWidget);
      await _tapText(t, 'حفظ');
      expect((await _added(t, db)).single.date, LocalDate(2026, 12, 26));
    });
  });

  group('categories', () {
    Finder grid() => find.bySemanticsLabel('الفئة');

    testWidgets('are the seven most used, then all', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t);
      expect(grid(), findsOneWidget);
      final x = <String, Offset>{
        for (final name in [
          'مطاعم وقهوة',
          'بقالة',
          'مواصلات',
          'تسوق',
          'سكن',
          'فواتير واتصالات',
          'صحة',
          'الكل',
        ])
          name: t.getCenter(find.text(name)),
      };
      // Right to left, four in a row.
      expect(x['مطاعم وقهوة']!.dx, greaterThan(x['بقالة']!.dx));
      expect(x['بقالة']!.dx, greaterThan(x['مواصلات']!.dx));
      expect(x['مواصلات']!.dx, greaterThan(x['تسوق']!.dx));
      expect(x['سكن']!.dy, greaterThan(x['تسوق']!.dy));
      expect(x['صحة']!.dx, greaterThan(x['الكل']!.dx));
      expect(find.text('تعليم'), findsNothing);
      semantics.dispose();
    });

    testWidgets('one from the whole list is shown as selected', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '5');
      await _tapText(t, 'الكل');
      await _tapText(t, 'تعليم');
      expect(_isSelected(t, 'تعليم'), isTrue);
      expect(find.text('صحة'), findsNothing);
      await _tapText(t, 'حفظ');
      expect(
        (await _added(t, db)).single.categoryId,
        (await _categories(t, db))['education'],
      );
    });

    testWidgets('the selected one stays in view in an edit too', (t) async {
      // Education is not among the most used, and health is the last of them.
      await _pumpForm(
        t,
        location: '/txn/$_coffee',
        seed: (db) async {
          await seedDemo(db);
          final id = (await categoryIds(db))['education']!;
          await db.customStatement(
            "UPDATE transactions SET category_id = '$id' "
            "WHERE id = '$_coffee'",
          );
        },
      );
      expect(_isSelected(t, 'تعليم'), isTrue);
      await _tapText(t, 'الكل');
      await _tap(t, find.text('صحة').last);
      expect(_isSelected(t, 'صحة'), isTrue);
      expect(find.text('تعليم'), findsOneWidget);
    });

    testWidgets('one can be added on the way', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '5');
      await _tapText(t, 'الكل');
      await _tapText(t, 'فئة جديدة');
      await t.enterText(find.byType(TextField), 'قطط');
      await t.pumpAndSettle();
      await _tapText(t, 'حفظ الفئة');
      expect(_amount('5'), findsOneWidget);
      expect(_isSelected(t, 'قطط'), isTrue);
      await _tapText(t, 'حفظ');
      final added = (await _added(t, db)).single;
      final category = (await _read(
        t,
        db.select(db.categories).get(),
      )).singleWhere((c) => c.name == 'قطط');
      expect(added.categoryId, category.id);
    });

    testWidgets('an archived one is not offered', (t) async {
      await _pumpForm(
        t,
        seed: (db) async {
          await seedDemo(db);
          await CategoryRepository(db)
              .setArchived((await categoryIds(db))['dining']!, true);
        },
      );
      expect(find.text('مطاعم وقهوة'), findsNothing);
      await _tapText(t, 'الكل');
      expect(find.text('مطاعم وقهوة'), findsNothing);
      // On the page, where it took the free place, and in the list.
      expect(find.text('تعليم'), findsNWidgets(2));
    });
  });

  group('a transfer', () {
    testWidgets('goes between two wallets', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '5000');
      await _tapText(t, 'تحويل');
      expect(find.text('من محفظة'), findsOneWidget);
      expect(find.text('إلى محفظة'), findsOneWidget);
      expect(find.text('بقالة'), findsNothing);
      await _tapText(t, 'حفظ التحويل');
      final row = (await _added(t, db)).single;
      expect(row.type, TxnType.transfer);
      expect(row.walletId, 'cash');
      expect(row.toWalletId, 'salary');
      expect(row.categoryId, isNull);
    });

    testWidgets('forgets a category chosen before', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '5000');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'تحويل');
      await _tapText(t, 'حفظ التحويل');
      expect((await _added(t, db)).single.categoryId, isNull);
    });

    testWidgets('can be turned around', (t) async {
      final semantics = t.ensureSemantics();
      final db = await _pumpForm(t, location: '/txn/new?type=transfer');
      await _type(t, '5');
      await _tap(t, find.bySemanticsLabel('اعكس المحفظتين'));
      await _tapText(t, 'حفظ التحويل');
      final row = (await _added(t, db)).single;
      expect((row.walletId, row.toWalletId), ('salary', 'cash'));
      semantics.dispose();
    });

    testWidgets('never has the same wallet on both sides', (t) async {
      final db = await _pumpForm(t, location: '/txn/new?type=transfer');
      await _type(t, '5');
      // From cash to salary: choosing salary to pay from swaps them.
      await _tapText(t, 'من محفظة');
      await _tap(t, find.text('الراتب').last);
      await _tapText(t, 'حفظ التحويل');
      final row = (await _added(t, db)).single;
      expect((row.walletId, row.toWalletId), ('salary', 'cash'));
    });

    testWidgets('needs a second wallet, which can be added', (t) async {
      await _pumpForm(t, seed: _seedWallets(['كاش']));
      await _type(t, '5');
      await _tapText(t, 'تحويل');
      expect(find.text('من محفظة'), findsNothing);
      expect(_canSave(t), isFalse);

      await _tapText(t, 'أضف محفظة ثانية');
      expect(appLocation(t), '/wallets/new');
      final container = ProviderScope.containerOf(
        t.element(find.byType(MsrofyApp)),
      );
      await pumpWork(
        t,
        container
            .read(walletRepositoryProvider)
            .save(
              const Wallet(
                id: 'bank',
                name: 'البنك',
                color: WalletColor.sky,
                openingBalance: 0,
                sortOrder: 1,
              ),
            ),
      );
      appRouter(t).pop();
      await t.pumpAndSettle();
      expect(_amount('5'), findsOneWidget);
      expect(find.text('البنك'), findsOneWidget);
      expect(_canSave(t), isTrue);
    });
  });

  group('editing', () {
    testWidgets('fills everything, and saves the same transaction', (t) async {
      final db = await _pumpForm(t, location: '/txn/$_coffee');
      final before = await _rows(t, db);
      expect(find.text('تعديل الحركة'), findsOneWidget);
      expect(_amount('4,500'), findsOneWidget);
      expect(_isSelected(t, 'مطاعم وقهوة'), isTrue);
      expect(find.text('كاش'), findsOneWidget);
      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text('قهوة الصباح'), findsOneWidget);

      await _type(t, '0');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'حفظ التعديل');
      expect(appLocation(t), '/settings');
      expect(await _rows(t, db), hasLength(before.length));
      final row = await _row(t, db, _coffee);
      final old = before.singleWhere((r) => r.id == _coffee);
      expect(row.amount, 45000);
      expect(row.categoryId, (await _categories(t, db))['groceries']);
      expect(row.note, 'قهوة الصباح');
      expect(row.createdAt, old.createdAt);
      expect(row.date, old.date);
    });

    testWidgets('shows a transfer, with its day', (t) async {
      await _pumpForm(t, location: '/txn/$_transfer');
      expect(_isSelected(t, 'تحويل'), isTrue);
      expect(_amount('200,000'), findsOneWidget);
      expect(find.text('الراتب'), findsOneWidget);
      expect(find.text('الادخار'), findsOneWidget);
      expect(find.text('23 ديسمبر'), findsOneWidget);
    });

    testWidgets('can turn an expense into a transfer, and back', (t) async {
      final db = await _pumpForm(t, location: '/txn/$_coffee');
      await _tapText(t, 'تحويل');
      await _tapText(t, 'حفظ التعديل');
      var row = await _row(t, db, _coffee);
      expect(row.type, TxnType.transfer);
      expect(row.categoryId, isNull);

      await _open(t, '/txn/$_coffee');
      await _tapText(t, 'مصروف');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'حفظ التعديل');
      row = await _row(t, db, _coffee);
      expect(row.type, TxnType.expense);
      expect(row.toWalletId, isNull);
    });

    testWidgets('keeps an archived category and wallet', (t) async {
      final db = await _pumpForm(
        t,
        location: '/txn/$_coffee',
        seed: (db) async {
          await seedDemo(db);
          await CategoryRepository(db)
              .setArchived((await categoryIds(db))['dining']!, true);
          await WalletRepository(db).setArchived('cash', true);
        },
      );
      expect(_isSelected(t, 'مطاعم وقهوة'), isTrue);
      expect(find.text('كاش'), findsOneWidget);

      // It can be chosen again after trying another one.
      await _tapText(t, 'بقالة');
      await _tapText(t, 'مطاعم وقهوة');
      await _type(t, '0');
      await _tapText(t, 'حفظ التعديل');
      final row = await _row(t, db, _coffee);
      expect(row.amount, 45000);
      expect(row.walletId, 'cash');
      expect(row.categoryId, (await _categories(t, db))['dining']);
    });

    testWidgets('keeps a day after today, saved before the clock went back', (
      t,
    ) async {
      final db = await _pumpForm(
        t,
        location: '/txn/$_coffee',
        clock: () => DateTime(2026, 12, 24, 12),
      );
      await _tapText(t, '25 ديسمبر');
      await _tapText(
        t,
        MaterialLocalizations.of(t.element(find.byType(DatePickerDialog)))
            .cancelButtonLabel,
      );
      await _type(t, '0');
      await _tapText(t, 'حفظ التعديل');
      final row = await _row(t, db, _coffee);
      expect(row.amount, 45000);
      expect(row.date, demoToday);
    });

    testWidgets('of a transaction that is gone says so', (t) async {
      await _pumpForm(t, location: '/txn/gone');
      expect(find.text('لم نجد هذه الحركة'), findsOneWidget);
      expect(find.byType(NumberPad), findsNothing);
    });
  });

  group('deleting', () {
    testWidgets('can be undone, without the edits on the page', (t) async {
      final semantics = t.ensureSemantics();
      final db = await _pumpForm(t, location: '/txn/$_coffee');
      final before = await _row(t, db, _coffee);
      await _type(t, '0');
      await _tap(t, find.bySemanticsLabel('حذف الحركة'));
      expect(appLocation(t), '/settings');
      expect(find.text('تم حذف الحركة'), findsOneWidget);
      expect((await _rows(t, db)).where((r) => r.id == _coffee), isEmpty);

      await _tapText(t, 'تراجع');
      expect(await _row(t, db, _coffee), before);
      semantics.dispose();
    });

    testWidgets('closes one page when tapped twice', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t, location: '/txn/$_coffee');
      await t.tap(find.bySemanticsLabel('حذف الحركة'));
      await t.tap(find.bySemanticsLabel('حذف الحركة'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(appLocation(t), '/settings');
      semantics.dispose();
    });

    testWidgets('that fails keeps the page open', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(
        t,
        location: '/txn/$_coffee',
        seed: (db) async {
          await seedDemo(db);
          await db.customStatement(
            'CREATE TRIGGER fail BEFORE DELETE ON transactions '
            "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
          );
        },
      );
      await _tap(t, find.bySemanticsLabel('حذف الحركة'));
      expect(t.takeException(), isNotNull);
      expect(appLocation(t), '/txn/$_coffee');
      expect(find.text('تعذّر الحذف. حاول مرة أخرى.'), findsOneWidget);
      expect(find.text('تم حذف الحركة'), findsNothing);
      semantics.dispose();
    });

    testWidgets('is not offered for a new transaction', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t);
      expect(find.bySemanticsLabel('حذف الحركة'), findsNothing);
      semantics.dispose();
    });
  });

  group('leaving', () {
    const question = 'تجاهل التعديلات؟';

    Future<void> close(WidgetTester t) =>
        _tap(t, find.bySemanticsLabel('إغلاق'));

    Future<void> androidBack(WidgetTester t) async {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }

    for (final (name, leave) in [
      ('the close button', close),
      ('the back button of Android', androidBack),
    ]) {
      testWidgets('with $name asks only after a change', (t) async {
        final semantics = t.ensureSemantics();
        await _pumpForm(t);
        await leave(t);
        expect(appLocation(t), '/settings');

        await _open(t, '/txn/$_coffee');
        await leave(t);
        expect(find.text(question), findsNothing);
        expect(appLocation(t), '/settings');

        await _open(t, '/txn/$_coffee');
        await _type(t, '0');
        await leave(t);
        expect(find.text(question), findsOneWidget);
        await _tapText(t, 'متابعة التعديل');
        expect(appLocation(t), '/txn/$_coffee');
        expect(_amount('45,000'), findsOneWidget);

        await leave(t);
        await _tapText(t, 'تجاهل');
        expect(appLocation(t), '/settings');
        semantics.dispose();
      });
    }

    testWidgets('does not ask after swapping the wallets twice', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t, location: '/txn/new?type=transfer');
      await _tap(t, find.bySemanticsLabel('اعكس المحفظتين'));
      await _tap(t, find.bySemanticsLabel('اعكس المحفظتين'));
      await close(t);
      expect(appLocation(t), '/settings');
      semantics.dispose();
    });

    testWidgets('does not ask after going back to today', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t);
      await _tapText(t, 'اليوم');
      await _tap(t, _dayInPicker('20'));
      await _confirmDate(t);
      await _tapText(t, '20 ديسمبر');
      await _tap(t, _dayInPicker('25'));
      await _confirmDate(t);
      await close(t);
      expect(appLocation(t), '/settings');
      semantics.dispose();
    });

    testWidgets('does not ask when the change was taken back', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t, location: '/txn/$_coffee');
      await _type(t, '0');
      await _tap(t, find.bySemanticsLabel('مسح رقم'));
      await close(t);
      expect(appLocation(t), '/settings');
      semantics.dispose();
    });
  });

  group('saving', () {
    testWidgets('twice quickly adds one, and closes one page', (t) async {
      final db = await _pumpForm(t);
      await _type(t, '4500');
      await _tapText(t, 'بقالة');
      await t.tap(find.text('حفظ'));
      await t.tap(find.text('حفظ'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      await t.tap(find.text('حفظ'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(await _added(t, db), hasLength(1));
      expect(appLocation(t), '/settings');
    });

    testWidgets('that fails keeps the page as it was', (t) async {
      final db = await _pumpForm(
        t,
        seed: (db) async {
          await seedDemo(db);
          await _failSaving(db);
        },
      );
      await _type(t, '4500');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'حفظ');
      expect(t.takeException(), isNotNull);
      expect(appLocation(t), '/txn/new');
      expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
      expect(_amount('4,500'), findsOneWidget);
      expect(_isSelected(t, 'بقالة'), isTrue);
      expect(_canSave(t), isTrue);

      await pumpWork(t, db.customStatement('DROP TRIGGER fail'));
      await _tapText(t, 'حفظ');
      expect(appLocation(t), '/settings');
      expect(await _added(t, db), hasLength(1));
    });

    testWidgets('warns about a budget that is used up', (t) async {
      // 214,500 of 250,000 before.
      await _pumpForm(t);
      await _type(t, '40000');
      await _tapText(t, 'بقالة');
      await _tapText(t, 'حفظ');
      expect(appLocation(t), '/settings');
      expect(
        find.text('تجاوزت ميزانية بقالة بـ ${ltrIsolate('4,500')}'),
        findsOneWidget,
      );
      await _tapText(t, 'الميزانية');
      expect(appLocation(t), '/budgets');
    });
  });

  group('on a small phone with the largest text', () {
    for (final (name, location, steps) in [
      ('all categories', '/txn/new', ['الكل']),
      ('a new category', '/txn/new', ['الكل', 'فئة جديدة']),
      ('the wallets', '/txn/new', ['كاش']),
      ('the note', '/txn/new', ['ملاحظة']),
      ('the pad and the button', '/txn/new', <String>[]),
      ('the missing page', '/txn/gone', <String>[]),
    ]) {
      testWidgets('$name can be used', (t) async {
        final semantics = t.ensureSemantics();
        await _pumpForm(
          t,
          location: location,
          textScale: 2,
          size: const Size(360, 640),
        );
        for (final step in steps) {
          await _tapText(t, step);
        }
        await expectUsableToTheEnd(t);
        semantics.dispose();
      });
    }

    testWidgets('the pad and the button stay in view', (t) async {
      await _pumpForm(t, textScale: 2, size: const Size(360, 640));
      expect(find.text('0').hitTestable(), findsOneWidget);
      expect(find.text('حفظ').hitTestable(), findsOneWidget);
      await _tapText(t, 'ملاحظة');
      await _tap(t, find.byType(TextField));
      expect(t.takeException(), isNull);
    });

    testWidgets('the first categories show that the page goes on', (t) async {
      await _pumpForm(t, textScale: 2, size: const Size(360, 640));
      expect(find.byType(CategoryDisk).hitTestable(), findsWidgets);
    });

    testWidgets('the keyboard of a sheet does not move the page', (t) async {
      await _pumpForm(t, textScale: 2, size: const Size(360, 640));
      final before = t.getRect(find.byType(NumberPad));
      await _tapText(t, 'ملاحظة');
      t.view.viewInsets = const FakeViewPadding(bottom: 330);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(t.getRect(find.byType(NumberPad)), before);
    });

    testWidgets('leaving can be answered', (t) async {
      final semantics = t.ensureSemantics();
      await _pumpForm(t, textScale: 2, size: const Size(360, 640));
      await _type(t, '5');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await expectUsable(t);
      semantics.dispose();
    });
  });

  String word(WidgetTester t, String ar, String en) =>
      find.text(ar).evaluate().isEmpty ? en : ar;

  Future<void> fill(WidgetTester t) async {
    await _type(t, '4500');
    await _tapText(t, word(t, 'مطاعم وقهوة', 'Dining & Coffee'));
  }

  screenMatrix('txn_empty', location: '/txn/new', seed: seedDemo);
  screenMatrix('txn_filled', location: '/txn/new', seed: seedDemo, act: fill);
  screenMatrix('txn_edit', location: '/txn/$_coffee', seed: seedDemo);
  screenMatrix(
    'txn_transfer',
    location: '/txn/new?type=transfer&wallet=salary',
    seed: seedDemo,
    act: (t) => _type(t, '200000'),
  );
  screenMatrix(
    'txn_dollar',
    location: '/txn/new',
    seed: _seedWallets(['Visa', 'Cash'], currency: 'USD'),
    act: (t) async {
      await _type(t, '1234.5');
      await _tapText(t, word(t, 'بقالة', 'Groceries'));
    },
  );
}
