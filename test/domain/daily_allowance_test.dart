import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/daily_allowance.dart';
import 'package:msrofy/domain/models.dart';

Budget budget(int amount, LocalDate startDate) =>
    Budget(id: 'b', categoryId: null, amount: amount, startDate: startDate);

final general = budget(1200000, LocalDate(2026, 11, 1));
final today = LocalDate(2026, 12, 25);

/// Spending of [before] earlier this month and [now] today.
DailyAllowance run(int before, int now) => dailyAllowance(
  general: general,
  today: today,
  spentByDay: {LocalDate(2026, 12, 1): before, today: now},
)!;

void main() {
  group('state and headline', () {
    test('available', () {
      final a = run(920000, 12500);
      expect(
        (a.state, a.headline, a.todayShare, a.monthRemaining, a.daysLeft),
        (AllowanceState.available, 27500, 40000, 267500, 7),
      );
      expect(
        (a.monthBudget, a.monthSpent, a.spentToday),
        (1200000, 932500, 12500),
      );
    });

    test('over today share only', () {
      final a = run(920000, 43500);
      expect(
        (a.state, a.headline, a.tomorrowShare),
        (AllowanceState.overDay, 3500, 39416),
      );
    });

    test('over month wins over day', () {
      final a = run(920000, 298000);
      expect((a.state, a.headline), (AllowanceState.overMonth, 18000));
    });

    test('over month from earlier days, with nothing spent today', () {
      final a = run(1218000, 0);
      expect((a.state, a.headline), (AllowanceState.overMonth, 18000));
    });

    test('spending exactly the share leaves zero, not over', () {
      final a = run(920000, 40000);
      expect((a.state, a.headline), (AllowanceState.available, 0));
    });

    test('spending exactly the month budget is not over', () {
      final a = run(1200000, 0);
      expect((a.state, a.headline), (AllowanceState.available, 0));
    });

    test('no budget', () {
      expect(
        dailyAllowance(general: null, spentByDay: {}, today: today),
        isNull,
      );
    });

    test('the example in the design spec', () {
      final a = dailyAllowance(
        general: budget(900, LocalDate(2026, 11, 1)),
        spentByDay: {LocalDate(2026, 12, 3): 300, LocalDate(2026, 12, 12): 10},
        today: LocalDate(2026, 12, 12),
      )!;
      expect((a.daysLeft, a.todayShare, a.headline), (20, 30, 20));
    });

    test('ignores other months and days after today', () {
      final a = dailyAllowance(
        general: general,
        today: today,
        spentByDay: {
          LocalDate(2026, 11, 30): 500000,
          LocalDate(2026, 12, 1): 920000,
          today: 12500,
          LocalDate(2026, 12, 26): 70000,
        },
      )!;
      expect((a.headline, a.monthSpent), (27500, 932500));
    });

    test('last day of the month has no tomorrow', () {
      final a = dailyAllowance(
        general: general,
        today: LocalDate(2026, 12, 31),
        spentByDay: {LocalDate(2026, 12, 1): 1000000},
      )!;
      expect((a.daysLeft, a.todayShare, a.tomorrowShare), (1, 200000, null));
    });
  });

  group('first month', () {
    final start = LocalDate(2026, 12, 25);

    DailyAllowance first(
      LocalDate today, {
      LocalDate? startDate,
      Map<LocalDate, int> spent = const {},
    }) => dailyAllowance(
      general: budget(1200000, startDate ?? start),
      today: today,
      spentByDay: spent,
    )!;

    test('counts only the days from the start date', () {
      final a = first(today);
      expect((a.monthBudget, a.todayShare), (270967, 38709));
      expect(a.firstMonth, DateRange(start, LocalDate(2026, 12, 31)));
      expect(monthBudgetFor(budget(1200000, start), today), 270967);
    });

    test('ignores spending dated before the start', () {
      final a = first(today, spent: {LocalDate(2026, 12, 10): 500000});
      expect(
        (a.state, a.monthSpent, a.todayShare, a.headline),
        (AllowanceState.available, 0, 38709, 38709),
      );
    });

    test('keeps the same budget on later days of that month', () {
      final a = first(LocalDate(2026, 12, 28), spent: {start: 20967});
      expect((a.monthBudget, a.todayShare), (270967, 62500));
      expect(a.firstMonth?.start, start);
    });

    test('the next month gets the whole budget', () {
      final a = first(LocalDate(2027, 1, 1));
      expect((a.monthBudget, a.firstMonth), (1200000, null));
    });

    test('the same month a year later gets the whole budget', () {
      final a = first(LocalDate(2027, 12, 26));
      expect((a.monthBudget, a.firstMonth), (1200000, null));
    });

    test('starting on day 1 gets the whole budget', () {
      final a = first(today, startDate: LocalDate(2026, 12, 1));
      expect((a.monthBudget, a.firstMonth), (1200000, null));
    });

    test('February', () {
      final feb15 = LocalDate(2027, 2, 15);
      expect(monthBudgetFor(budget(1200000, feb15), feb15), 600000);
    });

    test('a phone clock moved back a day starts the budget today', () {
      final a = first(LocalDate(2026, 12, 24));
      expect((a.monthBudget, a.todayShare), (309677, 38709));
      expect(a.firstMonth?.start, LocalDate(2026, 12, 24));
    });

    test('a phone clock moved back a month starts the budget today', () {
      final a = first(LocalDate(2026, 11, 30));
      expect((a.monthBudget, a.todayShare), (40000, 40000));
    });
  });

  group('monthStrip', () {
    List<DayBar> strip(
      Map<LocalDate, int> spent, {
      Budget? of,
      LocalDate? on,
    }) => monthStrip(
      allowance: dailyAllowance(
        general: of ?? general,
        spentByDay: spent,
        today: on ?? today,
      )!,
      spentByDay: spent,
      today: on ?? today,
    );

    test('draws past days against twice the share, today against it', () {
      final bars = strip({
        LocalDate(2026, 12, 1): 350000,
        LocalDate(2026, 12, 2): 18000,
        LocalDate(2026, 12, 3): 552000,
        today: 12500,
      });
      expect(bars, hasLength(31));
      expect((bars[0].kind, bars[0].fraction), (DayBarKind.past, 1.0));
      expect(bars[0].clipped, isTrue);
      expect((bars[1].fraction, bars[1].clipped), (0.225, false));
      expect((bars[3].kind, bars[3].fraction), (DayBarKind.past, 0.0));
      expect((bars[24].kind, bars[24].fraction), (DayBarKind.today, 0.3125));
      expect((bars[25].kind, bars[25].fraction), (DayBarKind.future, 0.0));
      expect(bars[30].kind, DayBarKind.future);
    });

    test('a day of exactly twice the share is full but not clipped', () {
      final bars = strip({
        LocalDate(2026, 12, 1): 840000,
        LocalDate(2026, 12, 2): 80000,
      });
      expect((bars[1].fraction, bars[1].clipped), (1.0, false));
    });

    test('today stops at full when the share is passed', () {
      final bars = strip({LocalDate(2026, 12, 1): 920000, today: 43500});
      expect((bars[24].fraction, bars[24].clipped), (1.0, false));
    });

    test('days before the first budget are inactive', () {
      final bars = strip({
        LocalDate(2026, 12, 10): 500000,
      }, of: budget(1200000, today));
      expect((bars[9].kind, bars[9].fraction), (DayBarKind.inactive, 0.0));
      expect(bars[23].kind, DayBarKind.inactive);
      expect(bars[24].kind, DayBarKind.today);
    });

    test('without a positive share the highest day is the scale', () {
      final bars = strip({
        LocalDate(2026, 12, 1): 1000000,
        LocalDate(2026, 12, 2): 250000,
      });
      expect((bars[0].fraction, bars[0].clipped), (1.0, false));
      expect(bars[1].fraction, 0.25);
      expect(bars[24].fraction, 0.0);
    });

    test('a share and spending of zero draw empty bars, not NaN', () {
      final bars = strip({}, of: budget(1, LocalDate(2026, 11, 1)));
      expect({for (final bar in bars) bar.fraction}, {0.0});
    });

    test('has one bar per day of a short month', () {
      expect(strip({}, on: LocalDate(2027, 2, 10)), hasLength(28));
    });
  });
}
