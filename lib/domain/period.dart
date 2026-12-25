import '../core/local_date.dart';
import 'models.dart';

enum PeriodKind { week, month, year }

/// A calendar week, month or year.
final class Period {
  factory Period.containing(
    PeriodKind kind,
    LocalDate date,
    WeekStart weekStart,
  ) => Period._(kind, weekStart, switch (kind) {
    PeriodKind.week => _weekOf(date, weekStart),
    PeriodKind.month => DateRange(date.firstOfMonth, date.lastOfMonth),
    PeriodKind.year => DateRange(
      LocalDate(date.year, 1, 1),
      LocalDate(date.year, 12, 31),
    ),
  });

  const Period._(this.kind, this._weekStart, this.range);

  final PeriodKind kind;
  final WeekStart _weekStart;
  final DateRange range;

  Period get previous =>
      Period.containing(kind, range.start.addDays(-1), _weekStart);
  Period get next => Period.containing(kind, range.end.addDays(1), _weekStart);

  /// Whether [today] is inside the period, before its last day.
  bool isPartial(LocalDate today) =>
      range.contains(today) && today != range.end;

  /// Days of the period up to and including [today]. Zero if it has not begun.
  int elapsedDays(LocalDate today) {
    if (today.isBefore(range.start)) return 0;
    if (today.isAfter(range.end)) return range.days;
    return range.start.daysUntil(today) + 1;
  }

  @override
  bool operator ==(Object other) =>
      other is Period && other.kind == kind && other.range == range;

  @override
  int get hashCode => Object.hash(kind, range);
}

DateRange _weekOf(LocalDate date, WeekStart weekStart) {
  final firstWeekday = switch (weekStart) {
    WeekStart.saturday => DateTime.saturday,
    WeekStart.sunday => DateTime.sunday,
    WeekStart.monday => DateTime.monday,
  };
  // Dart's % is never negative, so this is the days since the week began.
  final daysIntoWeek = (date.weekday - firstWeekday) % 7;
  final start = date.addDays(-daysIntoWeek);
  return DateRange(start, start.addDays(6));
}

/// The days of the previous period to compare [period] with: as many as have
/// elapsed when it is partial, and otherwise all of them.
DateRange comparisonRange(Period period, LocalDate today) {
  final previous = period.previous.range;
  if (!period.isPartial(today)) return previous;

  final end = previous.start.addDays(period.elapsedDays(today) - 1);
  // 30 March has no counterpart in February.
  return DateRange(
    previous.start,
    end.isAfter(previous.end) ? previous.end : end,
  );
}
