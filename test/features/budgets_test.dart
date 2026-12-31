import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/core/theme/tokens.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart' hide TxnRow;
import 'package:msrofy/data/db/mappers.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/budget_period.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/progress_bar.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/txns.dart';
import '../support/usable.dart';

const _editMonth = 'تعديل الميزانية العامة';
const _add = 'أضف ميزانية لفئة';
const _delete = 'حذف هذه الميزانية';
const _setBudget = 'حدد الميزانية';

String _n(String digits) => ltrIsolate(digits);

Future<AppDatabase> _pump(
  WidgetTester t, {
  Size size = const Size(390, 844),
  double textScale = 1,
  DateTime? now,
  Future<void> Function(AppDatabase)? seed = seedDemo,
}) => pumpApp(
  t,
  location: '/budgets',
  size: size,
  textScale: textScale,
  now: now,
  seed: seed,
);

/// A wallet and no budget.
Future<void> _seedNew(AppDatabase db) async {
  await seedCurrency(db);
  await WalletRepository(db).save(
    const Wallet(
      id: 'cash',
      name: 'كاش',
      color: WalletColor.lime,
      openingBalance: 0,
      sortOrder: 0,
    ),
  );
}

/// A general budget that starts today, with spending before it and after.
Future<void> _seedFirstMonth(AppDatabase db) async {
  await _seedNew(db);
  await BudgetRepository(db).setAmount(amount: 1200000, today: demoToday);
  final ids = await categoryIds(db);
  final txns = TxnRepository(db);
  await txns.save(
    txn('old', amount: 50000, category: ids['health'], date: '2026-12-20'),
    today: demoToday,
  );
  await txns.save(
    txn('new', amount: 10000, category: ids['health']),
    today: demoToday,
  );
}

/// The demo with [amount] more spent today on housing, which has no budget.
Future<void> Function(AppDatabase) _demoPlus(int amount) => (db) async {
  await seedDemo(db);
  final ids = await categoryIds(db);
  await TxnRepository(db).save(
    txn('extra', amount: amount, category: ids['housing']),
    today: demoToday,
  );
};

Future<T> _read<T>(WidgetTester t, Future<T> work) async {
  late T result;
  await pumpWork(t, work.then((value) => result = value));
  return result;
}

Future<List<Budget>> _saved(WidgetTester t, AppDatabase db) =>
    _read(t, db.select(db.budgets).map((row) => row.toModel()).get());

Future<Budget> _savedGeneral(WidgetTester t, AppDatabase db) async =>
    (await _saved(t, db)).singleWhere((b) => b.categoryId == null);

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String text) => _tap(t, find.text(text));

Future<void> _type(WidgetTester t, String amount) async {
  await t.enterText(find.byType(TextField), amount);
  await t.pumpAndSettle();
}

/// Opens the sheet of the general budget.
Future<void> _openGeneral(WidgetTester t) =>
    _tap(t, find.bySemanticsLabel(RegExp(_editMonth)));

bool _canSave(WidgetTester t) =>
    t.widget<AppButton>(find.widgetWithText(AppButton, 'حفظ')).onTap != null;

/// The colours of the category bars, from top to bottom.
List<Color> _barColors(WidgetTester t) => [
  for (final bar in t.widgetList<ProgressBar>(find.byType(ProgressBar)))
    if (bar.track == null) bar.color,
];

/// The colour of the general card, by a text in it.
Color? _cardColor(WidgetTester t, Finder text) {
  final ink = t.widget<Ink>(
    find.ancestor(of: text, matching: find.byType(Ink)).first,
  );
  return (ink.decoration! as BoxDecoration).color;
}

double _top(WidgetTester t, String text) => t.getTopLeft(find.text(text)).dy;

void main() {
  final month = find.text('ميزانية ديسمبر');

  group('the page', () {
    testWidgets('shows the budget of the month', (t) async {
      await _pump(t);
      expect(find.text('الميزانيات'), findsOneWidget);
      expect(month, findsOneWidget);
      expect(find.text(_n('267,500')), findsOneWidget);
      expect(find.text('باقي'), findsOneWidget);
      expect(find.text(_n('78%')), findsOneWidget);
      expect(
        find.text('صرفت ${_n('932,500')} من ${_n('1,200,000')}'),
        findsOneWidget,
      );
      expect(_cardColor(t, month), AppTokens.dark.hero.bg);
      expect(find.textContaining('الميزانية الكاملة'), findsNothing);
    });

    testWidgets('shows each category, the most used first', (t) async {
      await _pump(t);
      final rows = [
        ('مطاعم وقهوة', '105%', '126,000', '120,000', 'تجاوزت', '6,000'),
        ('بقالة', '86%', '214,500', '250,000', 'باقي', '35,500'),
        ('فواتير واتصالات', '83%', '75,000', '90,000', 'باقي', '15,000'),
        ('مواصلات', '61%', '92,000', '150,000', 'باقي', '58,000'),
      ];
      for (final (name, percent, spent, limit, word, rest) in rows) {
        expect(find.text(name), findsOneWidget);
        expect(find.text(_n(percent)), findsOneWidget);
        expect(find.text('${_n(spent)} من ${_n(limit)}'), findsOneWidget);
        expect(find.text('$word ${_n(rest)}'), findsOneWidget);
      }
      final tops = [for (final row in rows) _top(t, row.$1)];
      expect(tops, [...tops]..sort());
      const tokens = AppTokens.dark;
      expect(_barColors(t), [
        tokens.danger,
        tokens.warn,
        tokens.warn,
        tokens.accent,
      ]);
    });

    testWidgets('warns with the card from 80%', (t) async {
      // 80% of 1,200,000 is 960,000.
      await _pump(t, seed: _demoPlus(27500));
      expect(find.text(_n('80%')), findsOneWidget);
      expect(_cardColor(t, month), AppTokens.dark.heroOverDay.bg);
    });

    testWidgets('says how far the month is over its budget', (t) async {
      await _pump(t, seed: _demoPlus(285500));
      expect(find.text(_n('18,000')), findsOneWidget);
      expect(find.text('فوق الميزانية'), findsOneWidget);
      expect(find.text('باقي'), findsNothing);
      expect(_cardColor(t, month), AppTokens.dark.heroOverMonth.bg);
    });

    testWidgets('counts only the days of a first month', (t) async {
      await _pump(t, seed: _seedFirstMonth);
      expect(find.text(_n('260,967')), findsOneWidget);
      expect(
        find.text('صرفت ${_n('10,000')} من ${_n('270,967')}'),
        findsOneWidget,
      );
      expect(find.text('من 25 إلى 31 ديسمبر'), findsOneWidget);
      expect(find.text('الميزانية الكاملة تبدأ في 1 يناير'), findsOneWidget);
    });

    testWidgets('hides the budget of an archived category until it is back', (
      t,
    ) async {
      final db = await _pump(t);
      final id = (await _read(t, categoryIds(db)))['dining']!;
      await pumpWork(t, CategoryRepository(db).setArchived(id, true));
      expect(find.text('مطاعم وقهوة'), findsNothing);
      expect(find.text('بقالة'), findsOneWidget);
      await pumpWork(t, CategoryRepository(db).setArchived(id, false));
      expect(find.text('مطاعم وقهوة'), findsOneWidget);
      expect(find.text(_n('105%')), findsOneWidget);
    });

    testWidgets('can be read again after an error', (t) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement('ALTER TABLE budgets RENAME TO budgets_gone'),
      );
      db.markTablesUpdated([db.budgets]);
      await t.pumpAndSettle();
      expect(find.text('تعذّر فتح بياناتك'), findsOneWidget);
      await pumpWork(
        t,
        db.customStatement('ALTER TABLE budgets_gone RENAME TO budgets'),
      );
      await _tapText(t, 'إعادة المحاولة');
      expect(find.text(_n('267,500')), findsOneWidget);
    });
  });

  group('the budget of the month', () {
    testWidgets('can be set when there is none', (t) async {
      final db = await _pump(t, seed: _seedNew);
      expect(month, findsNothing);
      expect(find.text('ميزانيات الفئات'), findsNothing);
      expect(find.text(_add), findsOneWidget);
      await _tapText(t, _setBudget);
      expect(find.text('الميزانية العامة'), findsOneWidget);
      expect(find.text(_delete), findsNothing);
      expect(_canSave(t), isFalse);

      await _type(t, '1200000');
      // Only the days left in its first month count.
      expect(
        find.text(
          'من 25 إلى 31 ديسمبر: ميزانيتك ${_n('270,967')}، '
          'وسيبقى لك ${_n('270,967')}',
        ),
        findsOneWidget,
      );
      await _tapText(t, 'حفظ');
      expect(find.byType(TextField), findsNothing);
      expect(find.text(_n('270,967')), findsOneWidget);
      final saved = await _savedGeneral(t, db);
      expect(saved.amount, 1200000);
      expect(saved.startDate, demoToday);
    });

    testWidgets('keeps its start when the amount changes', (t) async {
      final db = await _pump(
        t,
        now: DateTime(2026, 12, 28, 12),
        seed: _seedFirstMonth,
      );
      await _openGeneral(t);
      expect(find.text('1,200,000'), findsOneWidget);
      await _type(t, '2400000');
      expect(
        find.text(
          'من 25 إلى 31 ديسمبر: ميزانيتك ${_n('541,935')}، '
          'وسيبقى لك ${_n('531,935')}',
        ),
        findsOneWidget,
      );
      await _tapText(t, 'حفظ');
      expect(
        find.text('صرفت ${_n('10,000')} من ${_n('541,935')}'),
        findsOneWidget,
      );
      expect((await _savedGeneral(t, db)).startDate, demoToday);
    });

    testWidgets('starts again after it is deleted', (t) async {
      final db = await _pump(t);
      await _openGeneral(t);
      await _tapText(t, _delete);
      expect(find.text('حذف «الميزانية العامة»؟'), findsOneWidget);
      await _tapText(t, 'حذف');
      expect(month, findsNothing);
      // The others stay.
      expect(find.text('بقالة'), findsOneWidget);
      await _tapText(t, _setBudget);
      await _type(t, '1200000');
      await _tapText(t, 'حفظ');
      expect((await _savedGeneral(t, db)).startDate, demoToday);
    });
  });

  group('the budget of a category', () {
    testWidgets('says what a new amount would leave', (t) async {
      final db = await _pump(t);
      await _tapText(t, 'مطاعم وقهوة');
      expect(find.text('ميزانية مطاعم وقهوة'), findsOneWidget);
      expect(find.text('120,000'), findsOneWidget);
      expect(
        find.text(
          'صرفت ${_n('126,000')} في هذه الفترة، وستتجاوزها بـ ${_n('6,000')}',
        ),
        findsOneWidget,
      );
      await _type(t, '150000');
      expect(
        find.text(
          'صرفت ${_n('126,000')} في هذه الفترة، وسيبقى لك ${_n('24,000')}',
        ),
        findsOneWidget,
      );
      await _tapText(t, 'حفظ');
      expect(find.text('تم الحفظ'), findsOneWidget);
      expect(find.text('${_n('126,000')} من ${_n('150,000')}'), findsOneWidget);
      final saved = (await _saved(
        t,
        db,
      )).singleWhere((b) => b.id == 'budget-dining');
      expect(saved.amount, 150000);
      expect(saved.startDate, LocalDate(2026, 11, 1));
    });

    testWidgets('needs an amount above zero', (t) async {
      await _pump(t);
      await _tapText(t, 'مطاعم وقهوة');
      expect(_canSave(t), isTrue);
      for (final amount in ['', '0', '1,5']) {
        await _type(t, amount);
        expect(_canSave(t), isFalse, reason: '"$amount"');
        expect(
          find.text('صرفت ${_n('126,000')} في هذه الفترة'),
          findsOneWidget,
        );
      }
    });

    testWidgets('can be added to active categories without one', (t) async {
      final db = await _pump(
        t,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          await CategoryRepository(db).setArchived(ids['fun']!, true);
        },
      );
      await _tapText(t, _add);
      expect(find.text('اختر فئة'), findsOneWidget);
      Finder inSheet(String name) => find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(name),
      );
      for (final name in ['سكن', 'صحة', 'تسوق']) {
        expect(inSheet(name), findsOneWidget, reason: name);
      }
      // With a budget, archived, and of income.
      for (final name in ['بقالة', 'مواصلات', 'ترفيه', 'راتب']) {
        expect(inSheet(name), findsNothing, reason: name);
      }

      await _tap(t, inSheet('صحة'));
      expect(find.text('ميزانية صحة'), findsOneWidget);
      expect(find.text(_delete), findsNothing);
      await _type(t, '60000');
      await _tapText(t, 'حفظ');
      expect(find.text('${_n('45,000')} من ${_n('60,000')}'), findsOneWidget);
      final id = (await _read(t, categoryIds(db)))['health'];
      final saved = (await _saved(
        t,
        db,
      )).singleWhere((b) => b.categoryId == id);
      expect(saved.amount, 60000);
      expect(saved.startDate, demoToday);
    });

    testWidgets('is deleted only when that is confirmed', (t) async {
      final db = await _pump(t);
      await _tapText(t, 'مطاعم وقهوة');
      await _tapText(t, _delete);
      expect(find.text('حذف «ميزانية مطاعم وقهوة»؟'), findsOneWidget);
      await _tapText(t, 'إلغاء');
      expect(find.byType(TextField), findsOneWidget);
      expect(await _saved(t, db), hasLength(5));

      await _tapText(t, _delete);
      await _tapText(t, 'حذف');
      expect(find.byType(TextField), findsNothing);
      expect(find.text('تم حذف الميزانية'), findsOneWidget);
      expect(find.text('مطاعم وقهوة'), findsNothing);
      expect(await _saved(t, db), hasLength(4));
    });

    testWidgets('works without one for the month', (t) async {
      await _pump(
        t,
        seed: (db) async {
          await _seedNew(db);
          final ids = await categoryIds(db);
          await BudgetRepository(db).setAmount(
            categoryId: ids['health'],
            amount: 60000,
            today: demoToday,
          );
        },
      );
      expect(find.text(_setBudget), findsOneWidget);
      expect(find.text('باقي ${_n('60,000')}'), findsOneWidget);
      expect(find.textContaining('مجموع ميزانيات الفئات'), findsNothing);
    });
  });

  group('categories above the month', () {
    String notice(String sum, String total) =>
        'مجموع ميزانيات الفئات ${_n(sum)}، '
        'وهو أكبر من الميزانية العامة ${_n(total)}';

    testWidgets('are pointed out, and can be saved', (t) async {
      final db = await _pump(t);
      expect(find.textContaining('مجموع ميزانيات الفئات'), findsNothing);
      await _tapText(t, 'بقالة');
      // Exactly the budget of the month is not above it.
      await _type(t, '840000');
      expect(find.textContaining('مجموع ميزانيات الفئات'), findsNothing);
      await _type(t, '900000');
      expect(find.text(notice('1,260,000', '1,200,000')), findsOneWidget);
      await _tapText(t, 'حفظ');
      expect(find.byType(TextField), findsNothing);
      expect(find.text(notice('1,260,000', '1,200,000')), findsOneWidget);
      expect(
        (await _saved(
          t,
          db,
        )).singleWhere((b) => b.id == 'budget-groceries').amount,
        900000,
      );
    });

    testWidgets('are pointed out when the month gets less', (t) async {
      await _pump(t);
      await _openGeneral(t);
      await _type(t, '500000');
      expect(find.text(notice('610,000', '500,000')), findsOneWidget);
    });

    testWidgets('leave out archived ones', (t) async {
      await _pump(
        t,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          final budgets = BudgetRepository(db);
          await budgets.setAmount(
            categoryId: ids['dining'],
            amount: 5000000,
            today: demoToday,
          );
          await CategoryRepository(db).setArchived(ids['dining']!, true);
        },
      );
      expect(find.text('بقالة'), findsOneWidget);
      expect(find.textContaining('مجموع ميزانيات الفئات'), findsNothing);
    });

    testWidgets('are compared with the full budget in a first month', (
      t,
    ) async {
      await _pump(
        t,
        seed: (db) async {
          await _seedFirstMonth(db);
          final ids = await categoryIds(db);
          // More than the 270,967 of this month.
          await BudgetRepository(db).setAmount(
            categoryId: ids['health'],
            amount: 400000,
            today: demoToday,
          );
        },
      );
      expect(find.text('صحة'), findsOneWidget);
      expect(find.textContaining('مجموع ميزانيات الفئات'), findsNothing);
    });
  });

  testWidgets('a failed save or deletion keeps the sheet open', (t) async {
    final db = await _pump(
      t,
      seed: (db) async {
        await seedDemo(db);
        for (final action in ['UPDATE', 'DELETE']) {
          await db.customStatement(
            'CREATE TRIGGER fail_$action BEFORE $action ON budgets '
            "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
          );
        }
      },
    );
    await _tapText(t, 'مطاعم وقهوة');
    await _type(t, '150000');
    await _tapText(t, 'حفظ');
    expect(t.takeException(), isNotNull);
    expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
    expect(find.text('150,000'), findsOneWidget);

    await _tapText(t, _delete);
    await _tapText(t, 'حذف');
    expect(t.takeException(), isNotNull);
    expect(find.text('تعذّر الحذف. حاول مرة أخرى.'), findsOneWidget);
    expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsNothing);

    await pumpWork(t, db.customStatement('DROP TRIGGER fail_UPDATE'));
    await _tapText(t, 'حفظ');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('${_n('126,000')} من ${_n('150,000')}'), findsOneWidget);
  });

  testWidgets('a second tap on save closes nothing else', (t) async {
    await pumpApp(t, seed: seedDemo, size: const Size(390, 1202));
    await _tapText(t, 'تقدر تصرف اليوم');
    expect(appLocation(t), '/budgets');
    await _tapText(t, 'مطاعم وقهوة');
    await _type(t, '150000');
    await t.tap(find.text('حفظ'));
    await t.tap(find.text('حفظ'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(appLocation(t), '/budgets');
  });

  testWidgets('long names and large amounts fit', (t) async {
    final semantics = t.ensureSemantics();
    for (final scale in [1.0, 2.0]) {
      await _pump(
        t,
        size: const Size(360, 640),
        textScale: scale,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          await (db.update(
            db.categories,
          )..where((c) => c.id.equals(ids['dining']!))).write(
            const CategoriesCompanion(
              nameKey: Value(null),
              name: Value('مطاعم ومقاهٍ وتوصيل الطعام إلى البيت'),
            ),
          );
          final budgets = BudgetRepository(db);
          for (final key in ['dining', 'groceries']) {
            await budgets.setAmount(
              categoryId: ids[key],
              amount: 999999999999,
              today: demoToday,
            );
          }
          await TxnRepository(db).save(
            txn('big', amount: 999999999999, category: ids['dining']),
            today: demoToday,
          );
        },
      );
      await expectUsableToTheEnd(t);
      await _tapText(t, 'مطاعم ومقاهٍ وتوصيل الطعام إلى البيت');
      await expectUsableToTheEnd(t);
    }
    semantics.dispose();
  });

  screenMatrix('budgets', location: '/budgets', seed: seedDemo);
  screenMatrix(
    'budgets_first_month',
    location: '/budgets',
    seed: _seedFirstMonth,
  );
  screenMatrix('budgets_empty', location: '/budgets', seed: _seedNew);
  screenMatrix(
    'budgets_over',
    location: '/budgets',
    seed: (db) async {
      await _demoPlus(285500)(db);
      final ids = await categoryIds(db);
      await BudgetRepository(db).setAmount(
        categoryId: ids['groceries'],
        amount: 900000,
        today: demoToday,
      );
    },
  );
  screenMatrix(
    'budget_edit',
    location: '/budgets',
    seed: seedDemo,
    act: (t) async {
      await t.scrollUntilVisible(find.text(_n('105%')), 100);
      await _tapText(t, _n('105%'));
      await _type(t, '150000');
    },
  );

  group('the period', () {
    const row = 'فترة الميزانية';
    final forty = BudgetPeriod(start: LocalDate(2026, 12, 10), days: 40);

    Future<void> seedForty(AppDatabase db) async {
      await seedDemo(db);
      await SettingsRepository(db)
          .update((s) => s.copyWith(budgetPeriod: () => forty));
    }

    Future<BudgetPeriod?> saved(WidgetTester t, AppDatabase db) async =>
        (await _read(t, SettingsRepository(db).load())).budgetPeriod;

    /// Types the two days in the picker.
    Future<void> pickDays(WidgetTester t, DateTime from, DateTime to) async {
      await _tapText(t, row);
      await _tapText(t, 'اختيار التاريخ');
      await _tap(t, find.byIcon(Icons.edit_outlined));
      final l = MaterialLocalizations.of(
        t.element(find.byType(TextField).first),
      );
      await t.enterText(
        find.byType(TextField).first,
        l.formatCompactDate(from),
      );
      await t.enterText(find.byType(TextField).last, l.formatCompactDate(to));
      await t.pumpAndSettle();
      await _tapText(t, l.okButtonLabel);
    }

    testWidgets('is the calendar month until one is chosen', (t) async {
      await _pump(t);
      expect(find.text('الشهر الميلادي'), findsOneWidget);
      expect(month, findsOneWidget);
    });

    testWidgets('of 40 days is saved and used at once', (t) async {
      final db = await _pump(t);
      await pickDays(t, DateTime(2026, 12, 10), DateTime(2027, 1, 18));
      expect(await saved(t, db), forty);
      expect(month, findsNothing);
      expect(find.text('الميزانية العامة'), findsOneWidget);
      expect(
        find.text('من 10 ديسمبر 2026 إلى 18 يناير 2027 · 40\u00A0يومًا'),
        findsOneWidget,
      );
    });

    testWidgets('of 41 days is refused', (t) async {
      final db = await _pump(t);
      await pickDays(t, DateTime(2026, 12, 10), DateTime(2027, 1, 19));
      expect(await saved(t, db), isNull);
      expect(
        find.text('الفترة أطول من 40 يومًا. اختر تاريخًا أقرب.'),
        findsOneWidget,
      );
    });

    testWidgets('that is over is refused', (t) async {
      final db = await _pump(t);
      await pickDays(t, DateTime(2026, 12), DateTime(2026, 12, 20));
      expect(find.text('يجب أن يكون اليوم ضمن الفترة.'), findsOneWidget);
      expect(await saved(t, db), isNull);
    });

    testWidgets('opens after it has been repeated', (t) async {
      await _pump(t, seed: seedForty, now: DateTime(2027, 6, 1, 12));
      await _tapText(t, row);
      await _tapText(t, 'اختيار التاريخ');
      expect(t.takeException(), isNull);
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
    });

    testWidgets('can go back to the calendar month', (t) async {
      final db = await _pump(t, seed: seedForty);
      await _tapText(t, row);
      await _tapText(t, 'العودة إلى الشهر الميلادي');
      expect(await saved(t, db), isNull);
      expect(month, findsOneWidget);
    });

    screenMatrix('budgets_period', location: '/budgets', seed: seedForty);
    screenMatrix(
      'budget_period_edit',
      location: '/budgets',
      seed: seedForty,
      act: (t) => _tapText(t, t.any(find.text(row)) ? row : 'Budget period'),
    );
  });
}
