import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/core/theme/tokens.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart' hide TxnRow;
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/budget_period.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/number_pad.dart';
import 'package:msrofy/ui/txn_row.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/txns.dart';

/// The whole page of the mockup, so that nothing is out of view.
const _tall = Size(390, 1202);

const _available = 'تقدر تصرف اليوم';
const _overDay = 'تجاوزت حصة اليوم بـ';
const _overMonth = 'تجاوزت ميزانيتك بـ';
const _strip = 'مصروف كل يوم من فترة الميزانية';

String _n(String digits) => ltrIsolate(digits);

/// The large amount of the card, with its currency.
Finder _headline(String digits) =>
    find.text('${_n(digits)}\u00A0د.ع', findRichText: true);

/// The demo, with [amount] more spent today on housing, which has no budget.
Future<void> Function(AppDatabase) _demoPlus(int amount) => (db) async {
  await seedDemo(db);
  final ids = await categoryIds(db);
  await TxnRepository(db).save(
    txn('extra', amount: amount, category: ids['housing']),
    today: demoToday,
  );
};

final Future<void> Function(AppDatabase) _seedOverDay = _demoPlus(31000);
final Future<void> Function(AppDatabase) _seedOverMonth = _demoPlus(285500);

/// Just after onboarding, without a budget.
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

/// Just after onboarding, with a budget that starts [today].
Future<void> Function(AppDatabase) _seedBudget(
  LocalDate today, [
  int amount = 1200000,
]) => (db) async {
  await _seedNew(db);
  await BudgetRepository(db).setAmount(amount: amount, today: today);
};

final Future<void> Function(AppDatabase) _seedFirstMonth = _seedBudget(
  demoToday,
);

/// The colour of the nearest surface behind [text].
Color? _surfaceOf(WidgetTester t, String text) {
  final ink = t.widget<Ink>(
    find.ancestor(of: find.text(text), matching: find.byType(Ink)).first,
  );
  return (ink.decoration! as BoxDecoration).color;
}

/// The strip of days in the card.
Finder _stripPaint() => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == _strip,
  ),
  matching: find.byType(CustomPaint),
);

void main() {
  group('the demo month', () {
    testWidgets('shows what can be spent today, and the figures behind it', (
      t,
    ) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      expect(find.text('مصروفي'), findsOneWidget);
      expect(find.text('ديسمبر 2026'), findsOneWidget);
      expect(find.text(_available), findsOneWidget);
      expect(_headline('27,500'), findsOneWidget);
      expect(
        find.text('صرفت ${_n('12,500')} من حصة اليوم ${_n('40,000')}'),
        findsOneWidget,
      );
      expect(
        find.text('باقي ${_n('267,500')} من ميزانيتك حتى 31 ديسمبر'),
        findsOneWidget,
      );
      expect(find.text('بقي 7 أيام'), findsOneWidget);
      expect(_surfaceOf(t, _available), AppTokens.dark.hero.bg);
    });

    testWidgets('shows income and spending', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      expect(find.text('دخل الشهر'), findsOneWidget);
      expect(find.text(_n('1,850,000')), findsOneWidget);
      expect(find.text('مصروف الشهر'), findsOneWidget);
      expect(find.text(_n('932,500')), findsOneWidget);
    });

    testWidgets('lists the budgets near their limit, most used first', (
      t,
    ) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      expect(find.text('ميزانيات قريبة من الحد'), findsOneWidget);
      final percents = [
        for (final p in ['105%', '86%', '83%'])
          t.getCenter(find.text(_n(p))).dx,
      ];
      // The first is on the right.
      expect(percents[0], greaterThan(percents[1]));
      expect(percents[1], greaterThan(percents[2]));
      expect(find.textContaining('%'), findsNWidgets(3));
      expect(find.text('تجاوزت ${_n('6,000')}'), findsOneWidget);
      expect(find.text('باقي ${_n('35,500')}'), findsOneWidget);
      expect(find.text('باقي ${_n('15,000')}'), findsOneWidget);
    });

    testWidgets('shows the last five transactions with their day', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      final rows = t.widgetList<TxnRow>(find.byType(TxnRow)).toList();
      expect(rows.map((r) => r.txn.amount), [4500, 8000, 19000, 7000, 250000]);
      String day(String detail, String day) => '\u2068$detail\u2069، $day';
      expect(find.text('قهوة الصباح'), findsOneWidget);
      expect(find.text(day('سوبرماركت', 'أمس')), findsOneWidget);
      expect(find.text(day('غداء', 'أمس')), findsOneWidget);
      expect(find.text(day('الراتب', '23 ديسمبر')), findsOneWidget);
    });
  });

  group('budgets near their limit', () {
    testWidgets('are hidden when there are none', (t) async {
      await pumpApp(t, size: _tall, seed: _seedFirstMonth);
      expect(find.text('ميزانيات قريبة من الحد'), findsNothing);
    });

    testWidgets('leave out archived categories', (t) async {
      await pumpApp(
        t,
        size: _tall,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          await CategoryRepository(db).setArchived(ids['dining']!, true);
        },
      );
      expect(find.text(_n('105%')), findsNothing);
      expect(find.text(_n('86%')), findsOneWidget);
    });

    testWidgets('are at most three', (t) async {
      await pumpApp(
        t,
        size: _tall,
        seed: (db) async {
          await seedDemo(db);
          final ids = await categoryIds(db);
          // 45,000 of 45,000: at the limit, but not past it.
          await BudgetRepository(db).setAmount(
            categoryId: ids['health'],
            amount: 45000,
            today: demoToday,
          );
        },
      );
      expect(find.textContaining('%'), findsNWidgets(3));
      expect(find.text(_n('100%')), findsOneWidget);
      expect(find.text('باقي ${_n('0')}'), findsOneWidget);
      expect(find.text(_n('83%')), findsNothing);
    });

    testWidgets('show without a general budget', (t) async {
      await pumpApp(
        t,
        size: _tall,
        seed: (db) async {
          await seedDemo(db);
          await BudgetRepository(db).delete('budget-general');
        },
      );
      expect(find.text('حدد الميزانية'), findsOneWidget);
      expect(find.text(_n('105%')), findsOneWidget);
    });
  });

  group('the card', () {
    testWidgets('in the first month counts from the start of the budget', (
      t,
    ) async {
      await pumpApp(t, size: _tall, seed: _seedFirstMonth);
      expect(_headline('38,709'), findsOneWidget);
      expect(find.text('أول ميزانية لك: من 25 إلى 31 ديسمبر'), findsOneWidget);
      expect(
        find.text('باقي ${_n('270,967')} من ميزانيتك حتى 31 ديسمبر'),
        findsOneWidget,
      );
    });

    testWidgets("past today's share", (t) async {
      await pumpApp(t, size: _tall, seed: _seedOverDay);
      expect(find.text(_overDay), findsOneWidget);
      expect(_headline('3,500'), findsOneWidget);
      expect(
        find.text('صرفت ${_n('43,500')} من ${_n('40,000')}'),
        findsOneWidget,
      );
      expect(find.text('حصة الغد ${_n('39,416')}'), findsOneWidget);
      expect(_surfaceOf(t, _overDay), AppTokens.dark.heroOverDay.bg);
    });

    testWidgets("past the month's budget", (t) async {
      await pumpApp(t, size: _tall, seed: _seedOverMonth);
      expect(find.text(_overMonth), findsOneWidget);
      expect(_headline('18,000'), findsOneWidget);
      expect(
        find.text('صرفت ${_n('1,218,000')} من ${_n('1,200,000')}'),
        findsOneWidget,
      );
      expect(find.text('لم يبقَ شيء من ميزانيتك'), findsOneWidget);
      expect(_surfaceOf(t, _overMonth), AppTokens.dark.heroOverMonth.bg);
    });

    for (final (day, text) in [
      (31, 'بقي يوم واحد'),
      (30, 'بقي يومان'),
      (25, 'بقي 7 أيام'),
      (12, 'بقي 20 يومًا'),
    ]) {
      testWidgets('on day $day says $text', (t) async {
        await pumpApp(
          t,
          size: _tall,
          now: DateTime(2026, 12, day, 12),
          seed: _seedBudget(LocalDate(2026, 11, 1)),
        );
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('is one button that reads its state and amount', (t) async {
      final semantics = t.ensureSemantics();
      await pumpApp(t, size: _tall, seed: seedDemo);
      final node = t.getSemantics(find.text(_available));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.label, startsWith('$_available\n27,500 دينار عراقي\n'));
      expect(node.label, contains('بقي 7 أيام'));
      // One description of the strip, without its days.
      expect(_strip.allMatches(node.label), hasLength(1));
      expect(node.label.split('\n'), isNot(contains('31')));
      semantics.dispose();
    });

    testWidgets('follows a transaction saved in the form', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      appRouter(t).push('/txn/new').ignore();
      await t.pumpAndSettle();
      for (final key in ['5', '000']) {
        await t.tap(
          find.descendant(of: find.byType(NumberPad), matching: find.text(key)),
        );
        await t.pump();
      }
      await t.tap(find.text('مواصلات'));
      await t.pumpAndSettle();
      await t.tap(find.text('حفظ'));
      await t.pumpAndSettle();

      expect(appLocation(t), '/');
      expect(_headline('22,500'), findsOneWidget);
      expect(find.text(_n('937,500')), findsOneWidget);
      expect(t.widgetList<TxnRow>(find.byType(TxnRow)).first.txn.amount, 5000);
    });

    testWidgets('starts over when the month changes', (t) async {
      var now = DateTime(2026, 12, 31, 23, 59);
      await pumpApp(t, size: _tall, clock: () => now, seed: seedDemo);
      expect(find.text('ديسمبر 2026'), findsOneWidget);
      now = DateTime(2027);
      await t.pump(const Duration(minutes: 1));
      await t.pumpAndSettle();
      expect(find.text('يناير 2027'), findsOneWidget);
      // 1,200,000 over 31 days.
      expect(_headline('38,709'), findsOneWidget);
      expect(find.text(_n('932,500')), findsNothing);
    });
  });

  group('the strip of days', () {
    testWidgets('starts on the right in Arabic', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      final width = t.getSize(_stripPaint()).width;
      // The first day is past the top, so its cap is drawn first.
      expect(
        _stripPaint(),
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          final bar = arguments.first as RRect;
          expect(bar.right, moreOrLessEquals(width));
          expect(bar.top, 0);
          return true;
        }),
      );
    });

    testWidgets('starts on the left in English', (t) async {
      await pumpApp(t, size: _tall, lang: 'en', seed: seedDemo);
      final strip = find.descendant(
        of: find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == 'Spending on each day of the budget period',
        ),
        matching: find.byType(CustomPaint),
      );
      expect(
        strip,
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          expect((arguments.first as RRect).left, moreOrLessEquals(0));
          return true;
        }),
      );
    });

    for (final (day, labels) in [(1, 2), (15, 3), (31, 2)]) {
      testWidgets('on day $day has $labels labels that do not collide', (
        t,
      ) async {
        await pumpApp(
          t,
          size: _tall,
          now: DateTime(2026, 12, day, 12),
          seed: _seedBudget(LocalDate(2026, 11, 1)),
        );
        expect(_stripPaint(), paintsExactlyCountTimes(#drawParagraph, labels));
      });
    }
  });

  group('opens', () {
    testWidgets('the budgets from the card', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      await t.tap(find.text(_available));
      await t.pumpAndSettle();
      expect(appLocation(t), '/budgets');
    });

    testWidgets('the budgets from one near its limit', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      await t.tap(find.text(_n('86%')));
      await t.pumpAndSettle();
      expect(appLocation(t), '/budgets');
    });

    testWidgets('the settings', (t) async {
      final semantics = t.ensureSemantics();
      await pumpApp(t, size: _tall, seed: seedDemo);
      await t.tap(find.bySemanticsLabel('الإعدادات'));
      await t.pumpAndSettle();
      expect(appLocation(t), '/settings');
      semantics.dispose();
    });

    testWidgets('all transactions, in their tab', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      await t.tap(find.text('عرض الكل'));
      await t.pumpAndSettle();
      expect(appLocation(t), '/activity');
      expect(appRouter(t).canPop(), isFalse);
    });

    testWidgets('a transaction to edit it', (t) async {
      await pumpApp(t, size: _tall, seed: seedDemo);
      await t.tap(find.text('قهوة الصباح'));
      await t.pumpAndSettle();
      expect(appLocation(t), '/txn/demo-32');
    });
  });

  group('without', () {
    testWidgets('a budget, asks for one', (t) async {
      await pumpApp(t, seed: _seedNew);
      expect(
        find.text('حدد ميزانيتك لتعرف كم تقدر تصرف كل يوم'),
        findsOneWidget,
      );
      await t.tap(find.text('حدد الميزانية'));
      await t.pumpAndSettle();
      expect(appLocation(t), '/budgets');
    });

    testWidgets('transactions, says how to add one', (t) async {
      await pumpApp(t, seed: _seedFirstMonth);
      expect(find.text('سجّل أول مصروف'), findsOneWidget);
      expect(find.text('آخر الحركات'), findsNothing);
      // The page fits the screen.
      final position = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, 0);
    });

    testWidgets('transactions this month, still shows the last ones', (
      t,
    ) async {
      await pumpApp(
        t,
        size: _tall,
        now: DateTime(2027, 1, 5, 12),
        seed: seedDemo,
      );
      expect(find.text('سجّل أول مصروف'), findsNothing);
      expect(find.byType(TxnRow), findsNWidgets(5));
    });

    testWidgets('its data yet, does not ask for a budget', (t) async {
      final asked = <bool>[];
      await pumpApp(t, size: _tall, seed: seedDemo, settle: false);
      for (var i = 0; i < 20; i++) {
        asked.add(
          find.text('حدد الميزانية').evaluate().isNotEmpty ||
              find.text('سجّل أول مصروف').evaluate().isNotEmpty,
        );
        await t.pump(const Duration(milliseconds: 1));
      }
      await t.pumpAndSettle();
      expect(asked, everyElement(isFalse));
      expect(_headline('27,500'), findsOneWidget);
    });
  });

  testWidgets('a failed read can be tried again', (t) async {
    final db = await pumpApp(t, size: _tall, seed: seedDemo);
    // Renamed away and back, as a stand-in for a database that cannot be read.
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
    await t.tap(find.text('إعادة المحاولة'));
    await t.pumpAndSettle();
    expect(_headline('27,500'), findsOneWidget);
  });

  testWidgets('long names and large amounts fit', (t) async {
    await pumpApp(
      t,
      size: const Size(360, 1202),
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
        await TxnRepository(db).save(
          txn('big', amount: 999999999999, category: ids['dining']),
          today: demoToday,
        );
      },
    );
    expect(t.takeException(), isNull);
    expect(find.text(_overMonth), findsOneWidget);
  });

  screenMatrix('home_demo', location: '/', height: 1202, seed: seedDemo);
  screenMatrix('home_first_month', location: '/', seed: _seedFirstMonth);
  screenMatrix('home_no_budget', location: '/', seed: _seedNew);
  screenMatrix(
    'home_over_day',
    location: '/',
    height: 1202,
    seed: _seedOverDay,
  );
  screenMatrix(
    'home_over_month',
    location: '/',
    height: 1202,
    seed: _seedOverMonth,
  );
  screenMatrix(
    'home_period',
    location: '/',
    height: 1202,
    seed: (db) async {
      await seedDemo(db);
      await SettingsRepository(db).update(
        (s) => s.copyWith(
          budgetPeriod: () =>
              BudgetPeriod(start: LocalDate(2026, 12, 10), days: 40),
        ),
      );
    },
  );
}
