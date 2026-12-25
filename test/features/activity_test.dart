import 'package:drift/drift.dart' show Value;
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/app_data_repository.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart' hide TxnRow;
import 'package:msrofy/data/db/mappers.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/circle_button.dart';
import 'package:msrofy/ui/pressable.dart';
import 'package:msrofy/ui/txn_row.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/txns.dart';

/// The whole page of the mockup.
const _tall = Size(390, 1052);

/// Tall enough for the whole demo month.
const _all = Size(390, 5000);

const _coffee = 'قهوة الصباح';

String _spent(String digits) => 'مصروف ${ltrIsolate(digits)}';

Future<AppDatabase> _pump(
  WidgetTester t, {
  Size size = _tall,
  Future<void> Function(AppDatabase)? seed = seedDemo,
}) => pumpApp(t, location: '/activity', size: size, seed: seed);

Future<void> _tapText(WidgetTester t, String text) => _tap(t, find.text(text));

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _search(WidgetTester t, String text) async {
  await t.enterText(find.byType(TextField), text);
  await t.pumpAndSettle();
}

Finder get _filterButton =>
    find.byWidgetPredicate((w) => w is CircleButton && w.icon == 'filter');

bool _hasDot(WidgetTester t) => t.widget<CircleButton>(_filterButton).dot;

/// Without scrolling, so that the page stays as it is behind the sheet.
Future<void> _openFilter(WidgetTester t) async {
  await t.tap(_filterButton);
  await t.pumpAndSettle();
}

/// Something in the filter sheet, not on the page behind it.
Finder _inSheet(String text) =>
    find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

Future<void> _choose(WidgetTester t, String option) =>
    _tap(t, _inSheet(option));

bool _isChosen(WidgetTester t, String option) =>
    t
        .widget<Pressable>(
          find.ancestor(of: _inSheet(option), matching: find.byType(Pressable)),
        )
        .selected ??
    false;

List<Txn> _shown(WidgetTester t) => [
  for (final row in t.widgetList<TxnRow>(find.byType(TxnRow))) row.txn,
];

Future<void> _swipe(WidgetTester t, String text, [double dx = 300]) async {
  await t.drag(find.text(text), Offset(dx, 0));
  await t.pumpAndSettle();
}

/// [count] expenses, on the days that [dayOf] gives.
Future<void> Function(AppDatabase) _seedMany(
  int count,
  LocalDate Function(int index) dayOf,
) => (db) async {
  await seedDemo(db);
  final ids = await categoryIds(db);
  await db.batch(
    (batch) => batch.insertAll(db.transactions, [
      for (var i = 0; i < count; i++)
        txn(
          'many-$i',
          category: ids['dining'],
          date: dayOf(i).toIso(),
        ).toCompanion(),
    ]),
  );
};

void main() {
  group('grouping', () {
    testWidgets('by day, with what was spent on each', (t) async {
      await _pump(t);
      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text(_spent('12,500')), findsOneWidget);
      expect(find.text('أمس'), findsOneWidget);
      expect(find.text(_spent('26,000')), findsOneWidget);
      expect(find.text('الأربعاء 23 ديسمبر'), findsOneWidget);
      expect(find.text(_spent('22,000')), findsOneWidget);
      // The day is in the title, not in the rows.
      expect(find.text('سوبرماركت'), findsOneWidget);
    });

    testWidgets('by week, from the first day in the settings', (t) async {
      final db = await _pump(t, size: _all);
      await _tapText(t, 'أسبوعي');
      expect(find.text('من 19 إلى 25 ديسمبر'), findsOneWidget);
      expect(find.text(_spent('157,500')), findsOneWidget);

      await pumpWork(
        t,
        SettingsRepository(db)
            .update((s) => s.copyWith(weekStart: WeekStart.sunday)),
      );
      expect(find.text('من 20 إلى 26 ديسمبر'), findsOneWidget);
      expect(find.text(_spent('143,500')), findsOneWidget);
    });

    testWidgets('by month, with the day in each row', (t) async {
      await _pump(t, size: _all);
      await _tapText(t, 'شهري');
      expect(find.text('ديسمبر 2026'), findsOneWidget);
      expect(find.text(_spent('932,500')), findsOneWidget);
      expect(find.text('نوفمبر 2026'), findsOneWidget);
      expect(find.text('\u2068سوبرماركت\u2069، أمس'), findsOneWidget);
    });

    testWidgets('leaves out the total of a group without spending', (t) async {
      await _pump(t);
      await _openFilter(t);
      await _choose(t, 'دخل');
      await _choose(t, 'تطبيق');
      expect(find.text('الأربعاء 23 ديسمبر'), findsOneWidget);
      expect(find.textContaining('مصروف'), findsNothing);
    });
  });

  testWidgets('a transaction opens when tapped', (t) async {
    await _pump(t);
    await _tapText(t, _coffee);
    expect(appLocation(t), startsWith('/txn/demo-'));
  });

  group('searching', () {
    testWidgets('looks in notes and category names', (t) async {
      await _pump(t, size: _all);
      await _search(t, 'قهوه');
      expect(find.text(_coffee), findsOneWidget);
      // Found by its category, "مطاعم وقهوة".
      expect(find.text('غداء'), findsOneWidget);
      expect(find.text('سوبرماركت'), findsNothing);
      // The search is visible, so the button has no dot for it.
      expect(_hasDot(t), isFalse);
    });

    testWidgets('without results can be cleared, with its text', (t) async {
      await _pump(t);
      await _search(t, 'طائرة');
      expect(find.text('لا نتائج مطابقة'), findsOneWidget);
      expect(find.byType(TxnRow), findsNothing);

      await _tapText(t, 'مسح الفلترة');
      expect(find.text('طائرة'), findsNothing);
      expect(find.text(_coffee), findsOneWidget);
    });

    testWidgets('goes on when the filter is applied and cleared', (t) async {
      await _pump(t, size: _all);
      await _search(t, 'قهوه');
      await _openFilter(t);
      await _choose(t, 'هذا الشهر');
      await _choose(t, 'تطبيق');
      final december = _shown(t);
      expect(december, isNotEmpty);
      expect(december.every((x) => x.date.month == 12), isTrue);
      expect(find.text('سوبرماركت'), findsNothing);

      await _openFilter(t);
      await _choose(t, 'مسح');
      expect(_shown(t).length, greaterThan(december.length));
      expect(find.text('قهوه'), findsOneWidget);
      expect(find.text('سوبرماركت'), findsNothing);
    });
  });

  group('the filter', () {
    testWidgets('is marked on its button until it is cleared', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t);
      expect(_hasDot(t), isFalse);
      expect(find.bySemanticsLabel('فلترة'), findsOneWidget);

      await _openFilter(t);
      await _choose(t, 'تحويل');
      await _choose(t, 'تطبيق');
      expect(find.byType(BottomSheet), findsNothing);
      expect(_hasDot(t), isTrue);
      expect(find.bySemanticsLabel('فلترة، مفعّلة'), findsOneWidget);
      expect(_shown(t).map((x) => x.type).toSet(), {TxnType.transfer});

      await _openFilter(t);
      expect(_isChosen(t, 'تحويل'), isTrue);
      await _choose(t, 'مسح');
      expect(find.byType(BottomSheet), findsNothing);
      expect(_hasDot(t), isFalse);
      expect(find.text(_coffee), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('changes nothing when its sheet is closed', (t) async {
      await _pump(t);
      final before = _shown(t);
      await _openFilter(t);
      await _choose(t, 'تحويل');
      await _tap(
        t,
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byWidgetPredicate(
            (w) => w is CircleButton && w.icon == 'x',
          ),
        ),
      );
      expect(_hasDot(t), isFalse);
      expect(_shown(t), before);

      await _openFilter(t);
      expect(_isChosen(t, 'تحويل'), isFalse);
      expect(_isChosen(t, 'الكل'), isTrue);
    });

    testWidgets('takes several categories and wallets', (t) async {
      await _pump(t, size: _all);
      await _openFilter(t);
      for (final option in ['بقالة', 'مواصلات', 'كاش', 'الادخار']) {
        await _choose(t, option);
      }
      await _choose(t, 'تطبيق');
      final ids = {for (final x in _shown(t)) x.id: (x.walletId, x.toWalletId)};
      expect(ids, isNotEmpty);
      expect(ids.values.toSet(), {('cash', null)});
      expect(find.text('سوبرماركت'), findsOneWidget);
      expect(find.text(_coffee), findsNothing);
    });

    testWidgets('finds a transfer by either wallet', (t) async {
      await _pump(t, size: _all);
      await _openFilter(t);
      await _choose(t, 'الادخار');
      await _choose(t, 'تطبيق');
      expect(_shown(t).single.toWalletId, 'savings');
    });

    testWidgets('shows three categories, and the rest when asked', (t) async {
      await _pump(t);
      await _openFilter(t);
      expect(_inSheet('مواصلات'), findsOneWidget);
      expect(_inSheet('سكن'), findsNothing);
      await _choose(t, 'كل الفئات');
      expect(_inSheet('كل الفئات'), findsNothing);
      await _choose(t, 'اشتراكات');
      await _choose(t, 'تطبيق');

      // One that is chosen stays in view.
      await _openFilter(t);
      expect(_isChosen(t, 'اشتراكات'), isTrue);
      expect(_inSheet('كل الفئات'), findsOneWidget);
    });

    testWidgets('offers only the categories of the chosen type', (t) async {
      await _pump(t, size: _all);
      await _openFilter(t);
      await _choose(t, 'بقالة');
      await _choose(t, 'دخل');
      expect(_inSheet('بقالة'), findsNothing);
      expect(_inSheet('عمل حر'), findsOneWidget);
      // The groceries are not kept out of sight, or nothing would match.
      await _choose(t, 'تطبيق');
      expect(_shown(t).map((x) => x.type).toSet(), {TxnType.income});

      await _openFilter(t);
      await _choose(t, 'تحويل');
      expect(_inSheet('الفئة'), findsNothing);
    });

    testWidgets('offers what is archived last', (t) async {
      await _pump(
        t,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          await CategoryRepository(db).setArchived(ids['groceries']!, true);
        },
      );
      await _openFilter(t);
      expect(_inSheet('بقالة'), findsNothing);
      await _choose(t, 'كل الفئات');
      await _choose(t, 'بقالة');
      await _choose(t, 'تطبيق');
      expect(find.text('سوبرماركت'), findsOneWidget);
    });

    testWidgets('starts over after all data is deleted', (t) async {
      final db = await _pump(t);
      await _search(t, 'قهوه');
      await _openFilter(t);
      await _choose(t, 'كاش');
      await _choose(t, 'تطبيق');
      await pumpWork(t, AppDataRepository(db).deleteAll());
      expect(appLocation(t), '/welcome');

      await pumpWork(t, seedDemo(db));
      appRouter(t).go('/activity');
      await t.pumpAndSettle();
      expect(_hasDot(t), isFalse);
      expect(find.text('قهوه'), findsNothing);
    });
  });

  group('the period', () {
    testWidgets('is this month or the one before it', (t) async {
      await _pump(t, size: _all);
      await _openFilter(t);
      await _choose(t, 'هذا الشهر');
      await _choose(t, 'تطبيق');
      expect(_shown(t).map((x) => x.date.month).toSet(), {12});

      await _openFilter(t);
      await _choose(t, 'الشهر السابق');
      expect(_isChosen(t, 'هذا الشهر'), isFalse);
      await _choose(t, 'تطبيق');
      expect(_shown(t).map((x) => x.date.month).toSet(), {11});
    });

    testWidgets('is taken off when tapped again', (t) async {
      await _pump(t);
      await _openFilter(t);
      await _choose(t, 'هذا الشهر');
      await _choose(t, 'هذا الشهر');
      expect(_isChosen(t, 'هذا الشهر'), isFalse);
      await _choose(t, 'تطبيق');
      expect(_hasDot(t), isFalse);
    });

    testWidgets('can be any days', (t) async {
      await _pump(t, size: _all);
      await _openFilter(t);
      // Ends after today, the last day that can be picked.
      await _choose(t, 'هذا الشهر');
      await _choose(t, 'اختر التاريخ');
      expect(t.takeException(), isNull);
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      for (final day in ['23', '24']) {
        await t.tap(
          find
              .descendant(
                of: find.byType(DateRangePickerDialog),
                matching: find.text(day),
              )
              .last,
        );
        await t.pumpAndSettle();
      }
      await _tapText(t, 'حفظ');
      expect(_isChosen(t, 'من 23 إلى 24 ديسمبر'), isTrue);
      await _choose(t, 'تطبيق');
      expect(_shown(t).map((x) => x.date.day).toSet(), {23, 24});
    });
  });

  group('deleting', () {
    for (final (side, dx) in [('right', 300.0), ('left', -300.0)]) {
      testWidgets('by swiping to the $side can be undone', (t) async {
        await _pump(t);
        final before = _shown(t);
        await _swipe(t, _coffee, dx);
        expect(find.text(_coffee), findsNothing);
        expect(find.text('تم حذف الحركة'), findsOneWidget);
        expect(find.text(_spent('8,000')), findsOneWidget);

        await _tapText(t, 'تراجع');
        expect(_shown(t), before);
        expect(find.text(_spent('12,500')), findsOneWidget);
        // The row is back in its place, not still off to the side.
        expect(t.getCenter(find.text(_coffee)).dx, inInclusiveRange(200, 390));
      });
    }

    testWidgets('two and undoing brings back the last only', (t) async {
      await _pump(t);
      await _swipe(t, _coffee);
      await _swipe(t, 'سوبرماركت');
      await _tapText(t, 'تراجع');
      expect(find.text('سوبرماركت'), findsOneWidget);
      expect(find.text(_coffee), findsNothing);
      expect(find.text('تراجع'), findsNothing);
    });

    testWidgets('the last one of a day removes the day', (t) async {
      await _pump(t);
      await _swipe(t, 'سوبرماركت');
      await _swipe(t, 'غداء');
      expect(find.text('أمس'), findsNothing);
      expect(find.text('اليوم'), findsOneWidget);
    });

    testWidgets('needs more than a small swipe', (t) async {
      await _pump(t);
      await _swipe(t, _coffee, 60);
      expect(find.text(_coffee), findsOneWidget);
      expect(find.text('تم حذف الحركة'), findsNothing);
    });

    testWidgets('is done at once when animations are off', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await _pump(t);
      await t.drag(find.text(_coffee), const Offset(200, 0));
      await t.pump();
      expect(find.text(_coffee), findsNothing);
      await t.pumpAndSettle();
      expect(find.text('تم حذف الحركة'), findsOneWidget);
    });

    testWidgets('that fails puts the row back', (t) async {
      await _pump(
        t,
        seed: (db) async {
          await seedDemo(db);
          await db.customStatement(
            'CREATE TRIGGER fail BEFORE DELETE ON transactions '
            "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
          );
        },
      );
      final place = t.getCenter(find.text(_coffee));
      await _swipe(t, _coffee);
      expect(t.takeException(), isNotNull);
      expect(find.text('تعذّر الحذف. حاول مرة أخرى.'), findsOneWidget);
      expect(t.getCenter(find.text(_coffee)), place);
    });

    testWidgets('is an action of the row for screen readers', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t);
      final node = t.getSemantics(find.text(_coffee));
      final data = node.getSemanticsData();
      // One thing to stop at, which opens and deletes.
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.flagsCollection.isButton, isTrue);
      const action = CustomSemanticsAction(label: 'حذف الحركة');
      expect(data.customSemanticsActionIds, [
        CustomSemanticsAction.getIdentifier(action),
      ]);

      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(action),
      );
      await t.pumpAndSettle();
      expect(find.text(_coffee), findsNothing);
      expect(find.text('تراجع'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('cannot happen by scrolling with a screen reader', (t) async {
      final semantics = t.ensureSemantics();
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      await _pump(t);
      final node = t.getSemantics(find.text(_coffee));
      final data = node.getSemanticsData();
      expect(data.hasAction(SemanticsAction.scrollLeft), isFalse);
      expect(data.hasAction(SemanticsAction.scrollRight), isFalse);

      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        data.customSemanticsActionIds!.single,
      );
      await t.pumpAndSettle();
      expect(find.text(_coffee), findsNothing);
      expect(find.text('تراجع'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('another tab does not lose the place in the list', (t) async {
    await _pump(t, size: const Size(390, 844));
    await t.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await t.pumpAndSettle();
    final shown = _shown(t);
    final top = t.getTopLeft(find.byType(TxnRow).first);
    expect(top.dy, lessThan(200));

    appRouter(t).go('/stats');
    await t.pumpAndSettle();
    expect(find.byType(TxnRow), findsNothing);
    appRouter(t).go('/activity');
    await t.pumpAndSettle();
    expect(_shown(t), shown);
    expect(t.getTopLeft(find.byType(TxnRow).first), top);
  });

  group('5,000 transactions build only the rows in view', () {
    testWidgets('over many days', (t) async {
      await _pump(
        t,
        size: const Size(390, 844),
        seed: _seedMany(5000, (i) => demoToday.addDays(-(i ~/ 3))),
      );
      expect(_shown(t).length, inInclusiveRange(5, 39));
    });

    testWidgets('in one month', (t) async {
      await _pump(
        t,
        size: const Size(390, 844),
        seed: _seedMany(5000, (i) => demoToday.addDays(-(i % 25))),
      );
      await _tapText(t, 'شهري');
      expect(_shown(t).length, inInclusiveRange(5, 39));
    });
  });

  testWidgets('without transactions there is nothing to search or filter', (
    t,
  ) async {
    await _pump(t, seed: seedCurrency);
    expect(find.text('لا توجد حركات بعد'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(_filterButton, findsNothing);
    expect(find.text('لا نتائج مطابقة'), findsNothing);
  });

  testWidgets('a failed read can be tried again', (t) async {
    final db = await _pump(t);
    // Renamed away and back, as a stand-in for a database that cannot be read.
    await pumpWork(
      t,
      db.customStatement('ALTER TABLE transactions RENAME TO txns_gone'),
    );
    db.markTablesUpdated([db.transactions]);
    await t.pumpAndSettle();
    expect(find.text('تعذّر فتح بياناتك'), findsOneWidget);

    await pumpWork(
      t,
      db.customStatement('ALTER TABLE txns_gone RENAME TO transactions'),
    );
    await _tapText(t, 'إعادة المحاولة');
    expect(find.text(_coffee), findsOneWidget);
  });

  testWidgets('long names and large amounts fit', (t) async {
    await pumpApp(
      t,
      location: '/activity',
      size: const Size(360, 640),
      textScale: 1.3,
      seed: (db) async {
        await seedDemo(db);
        final ids = await categoryIds(db);
        await (db.update(db.wallets)..where((w) => w.id.equals('cash'))).write(
          const WalletsCompanion(
            name: Value('محفظة النقود التي أحملها معي كل يوم'),
          ),
        );
        await db
            .into(db.transactions)
            .insert(
              txn(
                'big',
                amount: 999999999999,
                category: ids['dining'],
                date: '2026-12-23',
              ).toCompanion(),
            );
      },
    );
    await _openFilter(t);
    expect(t.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  screenMatrix(
    'activity_demo',
    location: '/activity',
    height: 1052,
    seed: seedDemo,
  );
  screenMatrix(
    'activity_filter',
    location: '/activity',
    seed: seedDemo,
    act: (t) async {
      await _openFilter(t);
      final sheet = t.element(find.byType(BottomSheet));
      final isArabic = Localizations.localeOf(sheet).languageCode == 'ar';
      for (final option
          in isArabic
              ? ['مصروف', 'هذا الشهر', 'بقالة', 'مطاعم وقهوة', 'كاش']
              : ['Expense', 'This month', 'Groceries', 'Dining & Coffee']) {
        await _choose(t, option);
      }
    },
  );
  screenMatrix(
    'activity_undo',
    location: '/activity',
    seed: seedDemo,
    act: (t) async {
      final row = find.byWidgetPredicate(
        (w) => w is TxnRow && w.txn.amount == 8000,
      );
      // Out of view on the small phone only.
      if (row.hitTestable().evaluate().isEmpty) {
        await t.ensureVisible(row);
        await t.pumpAndSettle();
      }
      await t.drag(row, const Offset(300, 0));
    },
  );
  screenMatrix('activity_empty', location: '/activity', seed: seedCurrency);
  screenMatrix(
    'activity_no_results',
    location: '/activity',
    seed: seedDemo,
    act: (t) => _search(t, 'xyz'),
  );
}
