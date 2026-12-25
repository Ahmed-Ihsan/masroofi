import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/db/database.dart' hide TxnRow;
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/domain/txn_filter.dart';
import 'package:msrofy/features/activity/activity_providers.dart';
import 'package:msrofy/features/stats/donut_chart.dart';
import 'package:msrofy/ui/circle_button.dart';
import 'package:msrofy/ui/txn_row.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/txns.dart';

/// The whole page of the mockup.
const _tall = Size(390, 1226);

const _noComparison = 'لا يوجد مصروف سابق للمقارنة';

Future<AppDatabase> _pump(
  WidgetTester t, {
  Size size = _tall,
  DateTime? now,
  DateTime Function()? clock,
  Future<void> Function(AppDatabase)? seed = seedDemo,
}) => pumpApp(
  t,
  location: '/stats',
  size: size,
  now: now,
  clock: clock,
  seed: seed,
);

Future<void> _tapText(WidgetTester t, String text) async {
  final finder = find.text(text);
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Finder _arrow(String icon) =>
    find.byWidgetPredicate((w) => w is CircleButton && w.icon == icon);

final Finder _previous = _arrow('back');
final Finder _next = _arrow('fwd');

bool _isEnabled(WidgetTester t, Finder arrow) =>
    t.widget<CircleButton>(arrow).onTap != null;

Future<void> _tapArrow(WidgetTester t, Finder arrow) async {
  await t.tap(arrow);
  await t.pumpAndSettle();
}

Finder _amount(String digits) => find.text(ltrIsolate(digits));

/// In the middle of the chart.
Finder _inChart(Finder finder) =>
    find.descendant(of: find.byType(DonutChart), matching: finder);

/// Taps the chart at [turn] of the way around it, clockwise from the top.
Future<void> _tapChart(
  WidgetTester t,
  double turn, {
  double radius = 98,
}) async {
  final angle = turn * 2 * pi;
  await t.tapAt(
    t.getCenter(find.byType(DonutChart)) +
        Offset(sin(angle), -cos(angle)) * radius,
  );
  await t.pumpAndSettle();
}

/// The "other" row, with the names of its categories.
final Finder _otherRow = find.textContaining('أخرى (');

ProviderContainer _container(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(MsrofyApp)));

/// A currency, a wallet and [expenses].
Future<void> Function(AppDatabase) _seed(
  List<({String category, int amount, String date})> expenses,
) => (db) async {
  await seedCurrency(db);
  await db
      .into(db.wallets)
      .insert(
        WalletsCompanion.insert(
          id: 'cash',
          name: 'كاش',
          color: WalletColor.lime,
          openingBalance: 0,
          sortOrder: 0,
        ),
      );
  final ids = await categoryIds(db);
  for (final (index, expense) in expenses.indexed) {
    await TxnRepository(db).save(
      txn(
        'seed-$index',
        amount: expense.amount,
        category: ids[expense.category],
        date: expense.date,
      ),
      today: LocalDate.parse(expense.date),
    );
  }
};

Future<void> _addExpense(
  WidgetTester t,
  AppDatabase db,
  String date,
  int amount,
) => pumpWork(t, () async {
  final ids = await categoryIds(db);
  await TxnRepository(db).save(
    txn('added-$date', amount: amount, category: ids['dining'], date: date),
    today: demoToday,
  );
}());

void main() {
  testWidgets('the demo month has the figures of the mockup', (t) async {
    await _pump(t);
    expect(find.text('ديسمبر 2026'), findsOneWidget);
    expect(_inChart(_amount('932,500')), findsOneWidget);
    expect(_inChart(find.text('إجمالي المصروف')), findsOneWidget);
    expect(_inChart(find.text('د.ع')), findsOneWidget);

    expect(find.text('أقل بـ ${ltrIsolate('12%')}'), findsOneWidget);
    expect(find.text('من أول 25 يومًا في نوفمبر'), findsOneWidget);
    expect(_amount('37,300'), findsOneWidget);

    for (final (percent, count) in const [
      (38, 1),
      (23, 1),
      (13, 1),
      (10, 1),
      (8, 2),
    ]) {
      expect(_amount('$percent%'), findsNWidgets(count));
    }
    expect(_otherRow, findsOneWidget);
    expect(
      find.textContaining('(\u2068صحة\u2069، \u2068تسوق\u2069)'),
      findsOneWidget,
    );
  });

  group('the period', () {
    testWidgets('cannot be in the future', (t) async {
      await _pump(t);
      expect(_isEnabled(t, _next), isFalse);

      await _tapArrow(t, _previous);
      expect(find.text('نوفمبر 2026'), findsOneWidget);
      expect(_inChart(_amount('1,060,000')), findsOneWidget);
      expect(_isEnabled(t, _next), isTrue);

      await _tapArrow(t, _next);
      expect(find.text('ديسمبر 2026'), findsOneWidget);
      expect(_isEnabled(t, _next), isFalse);
    });

    testWidgets('can be a week, from the first day in the settings', (t) async {
      final db = await _pump(t);
      await _tapText(t, 'أسبوع');
      expect(find.text('من 19 إلى 25 ديسمبر'), findsOneWidget);
      expect(_inChart(_amount('157,500')), findsOneWidget);
      // Today is its last day, so the whole week before counts.
      expect(find.text('أكثر بـ ${ltrIsolate('4%')}'), findsOneWidget);
      expect(find.text('من الأسبوع السابق'), findsOneWidget);

      await pumpWork(
        t,
        SettingsRepository(db)
            .update((s) => s.copyWith(weekStart: WeekStart.sunday)),
      );
      expect(find.text('من 20 إلى 26 ديسمبر'), findsOneWidget);
      expect(find.text('من أول 6 أيام في الأسبوع السابق'), findsOneWidget);
    });

    testWidgets('can be a year', (t) async {
      final db = await _pump(t);
      await _tapText(t, 'سنة');
      expect(find.text('2026'), findsOneWidget);
      expect(_inChart(_amount('1,992,500')), findsOneWidget);
      expect(find.text(_noComparison), findsOneWidget);
      expect(_isEnabled(t, _next), isFalse);

      await _addExpense(t, db, '2025-03-01', 1000000);
      expect(find.text('من أول 359 يومًا في سنة 2025'), findsOneWidget);
    });

    testWidgets('keeps its place when its length changes', (t) async {
      await _pump(t);
      await _tapArrow(t, _previous);
      await _tapText(t, 'سنة');
      expect(find.text('2026'), findsOneWidget);
      await _tapText(t, 'شهر');
      expect(find.text('نوفمبر 2026'), findsOneWidget);
    });

    testWidgets('moves on when the month changes', (t) async {
      var now = DateTime(2026, 12, 31, 23, 59);
      await _pump(t, clock: () => now);
      expect(find.text('ديسمبر 2026'), findsOneWidget);

      now = DateTime(2027);
      await t.pump(const Duration(minutes: 1));
      await t.pumpAndSettle();
      expect(find.text('يناير 2027'), findsOneWidget);
      expect(find.text('لا مصروف في هذه الفترة'), findsOneWidget);
    });

    testWidgets('leaves out days after today', (t) async {
      // The clock was moved back after these were recorded.
      await _pump(t, now: DateTime(2026, 12, 2, 12));
      expect(_inChart(_amount('368,000')), findsOneWidget);
      expect(_amount('184,000'), findsOneWidget);
    });
  });

  group('the comparison', () {
    testWidgets('of a past month is with the whole one before', (t) async {
      final db = await _pump(t);
      await _tapArrow(t, _previous);
      expect(find.text(_noComparison), findsOneWidget);

      await _addExpense(t, db, '2026-10-31', 1000000);
      expect(find.text('أكثر بـ ${ltrIsolate('6%')}'), findsOneWidget);
      expect(find.text('من أكتوبر'), findsOneWidget);
    });

    testWidgets('without earlier spending has no percentage', (t) async {
      await _pump(
        t,
        seed: _seed([(category: 'dining', amount: 5000, date: '2026-12-25')]),
      );
      expect(find.text(_noComparison), findsOneWidget);
      expect(find.textContaining('أقل'), findsNothing);
      expect(find.textContaining('أكثر'), findsNothing);
    });

    testWidgets('of equal spending says so', (t) async {
      await _pump(
        t,
        seed: _seed([
          (category: 'dining', amount: 5000, date: '2026-12-25'),
          (category: 'dining', amount: 5000, date: '2026-11-25'),
        ]),
      );
      expect(find.text('مثل'), findsOneWidget);
      expect(find.text('أول 25 يومًا في نوفمبر'), findsOneWidget);
    });

    testWidgets('names a shorter month as a whole', (t) async {
      await _pump(
        t,
        now: DateTime(2027, 3, 30, 12),
        seed: _seed([
          (category: 'dining', amount: 5000, date: '2027-03-01'),
          (category: 'dining', amount: 10000, date: '2027-02-28'),
        ]),
      );
      expect(find.text('أقل بـ ${ltrIsolate('50%')}'), findsOneWidget);
      expect(find.text('من فبراير'), findsOneWidget);
    });

    testWidgets('names the year of a month in another one', (t) async {
      await _pump(
        t,
        now: DateTime(2027, 1, 1, 12),
        seed: _seed([
          (category: 'dining', amount: 5000, date: '2027-01-01'),
          (category: 'dining', amount: 10000, date: '2026-12-01'),
        ]),
      );
      expect(find.text('من أول يوم في ديسمبر 2026'), findsOneWidget);
    });
  });

  group('the chart', () {
    testWidgets('shows a part when tapped, and the total again', (t) async {
      await _pump(t);
      // Housing is the first 38%.
      await _tapChart(t, 0.19);
      expect(_inChart(find.text('سكن')), findsOneWidget);
      expect(_inChart(_amount('350,000')), findsOneWidget);
      expect(_inChart(_amount('932,500')), findsNothing);

      await _tapChart(t, 0.19);
      expect(_inChart(_amount('932,500')), findsOneWidget);

      await _tapChart(t, 0.19);
      await _tapChart(t, 0.96);
      expect(_inChart(find.text('أخرى')), findsOneWidget);
      expect(_inChart(_amount('75,000')), findsOneWidget);
    });

    testWidgets('does nothing when tapped outside the ring', (t) async {
      await _pump(t);
      await _tapChart(t, 0.19, radius: 0);
      await _tapChart(t, 0.19, radius: 60);
      await _tapChart(t, 0.125, radius: 160);
      expect(_inChart(_amount('932,500')), findsOneWidget);

      await _tapChart(t, 0.19);
      await _tapChart(t, 0.19, radius: 60);
      expect(_inChart(_amount('350,000')), findsOneWidget);
    });

    testWidgets('shows the total again in another period', (t) async {
      await _pump(t);
      await _tapChart(t, 0.19);
      await _tapArrow(t, _previous);
      expect(_inChart(_amount('1,060,000')), findsOneWidget);
    });

    testWidgets('is described for screen readers', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t);
      final percents = [
        ('سكن', 38),
        ('بقالة', 23),
        ('مطاعم وقهوة', 13),
        ('مواصلات', 10),
        ('فواتير واتصالات', 8),
        ('أخرى', 8),
      ].map((x) => '${x.$1} ${ltrIsolate('${x.$2}%')}').join('، ');
      expect(find.bySemanticsLabel('توزيع المصروف: $percents'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('does not cut its title when the text is large', (t) async {
      await pumpApp(
        t,
        location: '/stats',
        size: const Size(360, 640),
        textScale: 2,
        seed: seedDemo,
      );
      final title = t.renderObject<RenderParagraph>(
        find.descendant(
          of: _inChart(find.text('إجمالي المصروف')),
          matching: find.byType(RichText),
        ),
      );
      expect(title.didExceedMaxLines, isFalse);
    });

    testWidgets('of one category is a whole ring', (t) async {
      await _pump(
        t,
        seed: _seed([(category: 'dining', amount: 5000, date: '2026-12-25')]),
      );
      expect(_amount('100%'), findsOneWidget);
      expect(
        _inChart(find.byType(CustomPaint)),
        paints
          ..circle(radius: 98, strokeWidth: 24, style: PaintingStyle.stroke),
      );
    });

    testWidgets('has a part for less than 1%', (t) async {
      await _pump(
        t,
        seed: _seed([
          (category: 'housing', amount: 1000000, date: '2026-12-01'),
          (category: 'dining', amount: 1000, date: '2026-12-02'),
        ]),
      );
      expect(_amount('<1%'), findsOneWidget);
      expect(
        _inChart(find.byType(CustomPaint)),
        paints
          ..arc()
          // 4 degrees wide, so the gap to its neighbours stays empty.
          ..something(
            (method, arguments) =>
                method == #drawRRect &&
                ((arguments.first as RRect).width - 4 * pi / 180 * 98).abs() <
                    0.01,
          ),
      );
      // Its middle, half of 4 degrees and half a gap before the top.
      await _tapChart(t, 1 - 3.46 / 360);
      expect(_inChart(_amount('1,000')), findsOneWidget);
    });
  });

  group('the parts of the ring', () {
    const degree = pi / 180;
    final least = 4 * degree + donutGap;

    void expectFull(List<DonutSlot> slots) {
      var end = 0.0;
      for (final slot in slots) {
        expect(slot.start, closeTo(end, 1e-9));
        end = slot.start + slot.sweep;
      }
      expect(end, closeTo(2 * pi, 1e-9));
    }

    test('are as large as their amounts', () {
      final slots = donutSlots([50, 30, 20]);
      expectFull(slots);
      expect(slots[0].sweep, closeTo(pi, 1e-9));
      expect(slots[1].sweep, closeTo(0.6 * pi, 1e-9));
    });

    test('are never too small to see, at the expense of the large ones', () {
      final slots = donutSlots([1000000, 500000, 10, 1]);
      expectFull(slots);
      expect(slots[2].sweep, closeTo(least, 1e-9));
      expect(slots[3].sweep, closeTo(least, 1e-9));
      expect(slots[0].sweep, closeTo(2 * slots[1].sweep, 1e-9));
    });

    test('stay large enough after giving to smaller ones', () {
      // The third is just above the least until the last ones take their share.
      final slots = donutSlots([9000, 200, 185, 1, 1, 1]);
      expectFull(slots);
      for (final slot in slots) {
        expect(slot.sweep, greaterThanOrEqualTo(least - 1e-9));
      }
    });

    test('are one whole turn for one amount, and none for none', () {
      expect(donutSlots([7]).single.sweep, closeTo(2 * pi, 1e-9));
      expect(donutSlots([]), isEmpty);
    });
  });

  group('the breakdown', () {
    testWidgets('shows what is in "other" when tapped', (t) async {
      await _pump(t, size: const Size(390, 1500));
      expect(find.text('صحة'), findsNothing);

      await t.tap(_otherRow);
      await t.pumpAndSettle();
      expect(find.text('صحة'), findsOneWidget);
      expect(_amount('45,000'), findsOneWidget);
      expect(find.text('تسوق'), findsOneWidget);
      expect(_amount('30,000'), findsOneWidget);

      await t.tap(_otherRow);
      await t.pumpAndSettle();
      expect(find.text('صحة'), findsNothing);
    });

    testWidgets('tells screen readers whether "other" is open', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t, size: const Size(390, 1500));
      SemanticsNode row() => t.getSemantics(_otherRow);
      expect(
        row(),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      await t.tap(_otherRow);
      await t.pumpAndSettle();
      expect(row(), isSemantics(hasExpandedState: true, isExpanded: true));
      semantics.dispose();
    });

    testWidgets('opens the transactions of a category', (t) async {
      final db = await _pump(t);
      final ids = await categoryIds(db);
      // Left from before, and would hide everything.
      _container(t)
          .read(activityFilterProvider.notifier)
          .set(const TxnFilter(query: 'xyz', walletIds: {'savings'}));

      await _tapText(t, 'مواصلات');
      expect(appLocation(t), '/activity');
      final filter = _container(t).read(activityFilterProvider);
      expect(filter.categoryIds, {ids['transport']});
      expect(
        filter.range,
        DateRange(LocalDate(2026, 12, 1), LocalDate(2026, 12, 31)),
      );
      expect(filter.query, isEmpty);
      expect(filter.walletIds, isEmpty);
      expect(
        [
          for (final row in t.widgetList<TxnRow>(find.byType(TxnRow)))
            row.txn.amount,
        ],
        [8000, 7000, 35000, 42000],
      );
    });

    testWidgets('opens a category inside "other", in its period', (t) async {
      final db = await _pump(t, size: const Size(390, 1500));
      final ids = await categoryIds(db);
      await t.tap(_otherRow);
      await t.pumpAndSettle();
      await _tapText(t, 'صحة');
      expect(appLocation(t), '/activity');
      final filter = _container(t).read(activityFilterProvider);
      expect(filter.categoryIds, {ids['health']});
      expect(
        filter.range,
        DateRange(LocalDate(2026, 12, 1), LocalDate(2026, 12, 31)),
      );
    });
  });

  testWidgets('without spending says what to do', (t) async {
    await _pump(t, seed: seedCurrency);
    expect(_inChart(_amount('0')), findsOneWidget);
    expect(find.text('لا مصروف في هذه الفترة'), findsOneWidget);
    expect(find.text('توزيع المصروف'), findsNothing);
    expect(find.text(_noComparison), findsNothing);
    expect(_isEnabled(t, _previous), isTrue);
  });

  testWidgets('follows a new transaction', (t) async {
    final db = await _pump(t);
    await _addExpense(t, db, '2026-12-25', 7500);
    expect(_inChart(_amount('940,000')), findsOneWidget);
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
    await t.tap(find.text('إعادة المحاولة'));
    await t.pumpAndSettle();
    expect(_inChart(_amount('932,500')), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('long names and large amounts fit, text ×$scale', (t) async {
      await pumpApp(
        t,
        location: '/stats',
        size: const Size(360, 2600),
        textScale: scale,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          for (final key in ['dining', 'shopping']) {
            await (db.update(
              db.categories,
            )..where((c) => c.id.equals(ids[key]!))).write(
              CategoriesCompanion(
                nameKey: const Value(null),
                name: Value('مطاعم ومقاهٍ وتوصيل الطعام إلى البيت $key'),
              ),
            );
          }
          for (var i = 0; i < 3; i++) {
            await TxnRepository(db).save(
              txn('big-$i', amount: kMaxMinor, category: ids['dining']),
              today: demoToday,
            );
          }
        },
      );
      await _tapChart(t, 0.5);
      expect(_inChart(_amount('3,000,000,125,997')), findsOneWidget);
      await t.tap(_otherRow);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  screenMatrix(
    'stats_demo',
    location: '/stats',
    height: _tall.height,
    seed: seedDemo,
  );
  screenMatrix('stats_empty', location: '/stats', seed: seedCurrency);
  screenMatrix(
    'stats_single',
    location: '/stats',
    seed: _seed([(category: 'dining', amount: 5000, date: '2026-12-25')]),
  );
}
