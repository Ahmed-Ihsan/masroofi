import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/domain/period.dart';

DateRange range(String start, String end) =>
    DateRange(LocalDate.parse(start), LocalDate.parse(end));

Period period(
  PeriodKind kind,
  String date, [
  WeekStart weekStart = WeekStart.saturday,
]) => Period.containing(kind, LocalDate.parse(date), weekStart);

void main() {
  test('a week begins on the chosen day', () {
    DateRange week(WeekStart start, [String date = '2026-12-25']) =>
        period(PeriodKind.week, date, start).range;

    expect(week(WeekStart.saturday), range('2026-12-19', '2026-12-25'));
    expect(week(WeekStart.sunday), range('2026-12-20', '2026-12-26'));
    expect(week(WeekStart.monday), range('2026-12-21', '2026-12-27'));
    expect(
      week(WeekStart.saturday, '2026-12-26'),
      range('2026-12-26', '2027-01-01'),
    );
  });

  test('a month and a year cover all their days', () {
    expect(
      period(PeriodKind.month, '2028-02-10').range,
      range('2028-02-01', '2028-02-29'),
    );
    expect(
      period(PeriodKind.year, '2026-12-25').range,
      range('2026-01-01', '2026-12-31'),
    );
  });

  test('previous and next are the neighbouring periods', () {
    expect(
      period(PeriodKind.month, '2026-12-25').previous.range,
      range('2026-11-01', '2026-11-30'),
    );
    expect(
      period(PeriodKind.year, '2026-12-25').next.range,
      range('2027-01-01', '2027-12-31'),
    );
    final week = period(PeriodKind.week, '2026-12-25', WeekStart.monday);
    expect(week.previous.range, range('2026-12-14', '2026-12-20'));
    expect(week.next.range, range('2026-12-28', '2027-01-03'));
    expect(week.next.previous, week);
  });

  test('is partial until its last day', () {
    final december = period(PeriodKind.month, '2026-12-25');
    expect(december.isPartial(LocalDate(2026, 12, 1)), isTrue);
    expect(december.isPartial(LocalDate(2026, 12, 30)), isTrue);
    expect(december.isPartial(LocalDate(2026, 12, 31)), isFalse);
    expect(december.isPartial(LocalDate(2027, 1, 5)), isFalse);
    expect(december.isPartial(LocalDate(2026, 11, 30)), isFalse);
  });

  test('counts the days elapsed so far', () {
    final december = period(PeriodKind.month, '2026-12-25');
    expect(december.elapsedDays(LocalDate(2026, 12, 1)), 1);
    expect(december.elapsedDays(LocalDate(2026, 12, 25)), 25);
    expect(december.elapsedDays(LocalDate(2027, 3, 1)), 31);
    expect(december.elapsedDays(LocalDate(2026, 11, 20)), 0);
  });

  group('comparisonRange', () {
    DateRange compare(PeriodKind kind, String date, String today) =>
        comparisonRange(period(kind, date), LocalDate.parse(today));

    test('a partial period compares with as many days of the previous', () {
      expect(
        compare(PeriodKind.month, '2026-12-25', '2026-12-25'),
        range('2026-11-01', '2026-11-25'),
      );
      expect(
        compare(PeriodKind.year, '2026-12-25', '2026-12-25'),
        range('2025-01-01', '2025-12-25'),
      );
      expect(
        compare(PeriodKind.week, '2026-12-25', '2026-12-20'),
        range('2026-12-12', '2026-12-13'),
      );
    });

    test('stops at the end of a shorter previous period', () {
      for (final today in ['2027-03-29', '2027-03-30', '2027-03-31']) {
        expect(
          compare(PeriodKind.month, today, today),
          range('2027-02-01', '2027-02-28'),
        );
      }
    });

    test('a complete period compares with the whole previous one', () {
      expect(
        compare(PeriodKind.month, '2026-11-10', '2026-12-25'),
        range('2026-10-01', '2026-10-31'),
      );
      expect(
        compare(PeriodKind.week, '2026-12-25', '2026-12-25'),
        range('2026-12-12', '2026-12-18'),
      );
      // The last day of a short month still compares with all of a long one.
      expect(
        compare(PeriodKind.month, '2027-02-28', '2027-02-28'),
        range('2027-01-01', '2027-01-31'),
      );
    });
  });
}
