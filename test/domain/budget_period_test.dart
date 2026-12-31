import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/budget_period.dart';
import 'package:msrofy/domain/daily_allowance.dart';
import 'package:msrofy/domain/models.dart';

void main() {
  final start = LocalDate(2026, 12, 10);
  final period = BudgetPeriod(start: start, days: 40);
  final first = DateRange(start, LocalDate(2027, 1, 18));

  test('is as long as chosen, across the end of a year', () {
    expect(first.days, 40);
    expect(period.containing(start), first);
    expect(period.containing(first.end), first);
  });

  test('is followed by one of the same length', () {
    final next = DateRange(LocalDate(2027, 1, 19), LocalDate(2027, 2, 27));
    expect(next.days, 40);
    expect(period.containing(next.start), next);
    expect(period.containing(next.end), next);
    expect(period.containing(start.addDays(400)).start, start.addDays(400));
  });

  test("still has today in it when the phone's clock is moved back", () {
    final before = DateRange(start.addDays(-40), start.addDays(-1));
    expect(period.containing(start.addDays(-1)), before);
    expect(period.containing(start.addDays(-40)), before);
  });

  test('has 1 to 40 days', () {
    expect(BudgetPeriod(start: start, days: 1).containing(start).days, 1);
    for (final days in [0, 41]) {
      expect(() => BudgetPeriod(start: start, days: days), throwsArgumentError);
    }
  });

  group('the allowance', () {
    final today = LocalDate(2026, 12, 25);
    // Made in the middle of the period.
    final general = Budget(
      id: 'b',
      categoryId: null,
      amount: 400000,
      startDate: today,
    );
    DailyAllowance on(LocalDate day, Map<LocalDate, int> spent) =>
        dailyAllowance(
          general: general,
          spentByDay: spent,
          today: day,
          period: period,
        )!;

    test('has the full budget and all spending from the first day', () {
      final a = on(today, {start.addDays(-1): 999, start: 100000, today: 5000});
      expect(
        (a.monthBudget, a.monthSpent, a.monthRemaining, a.firstMonth),
        (400000, 105000, 295000, null),
      );
      expect((a.daysLeft, a.todayShare, a.headline), (25, 12000, 7000));
      expect(a.period, first);
    });

    test('starts over the day after the last one', () {
      final last = on(first.end, {start: 100000});
      expect((last.daysLeft, last.tomorrowShare), (1, null));
      final next = on(first.end.addDays(1), {start: 100000});
      expect((next.daysLeft, next.monthSpent), (40, 0));
    });

    test('has a bar for each day', () {
      final spent = {start: 100000, today: 5000};
      final bars = monthStrip(
        allowance: on(today, spent),
        spentByDay: spent,
        today: today,
      );
      expect(bars, hasLength(40));
      expect(bars.first.kind, DayBarKind.past);
      expect(bars[15].kind, DayBarKind.today);
      expect(bars.last.kind, DayBarKind.future);
    });
  });
}
