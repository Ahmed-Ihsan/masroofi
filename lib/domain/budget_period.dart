import '../core/local_date.dart';

/// The days a budget is for, when they are not those of a calendar month. The
/// next period follows the last one and is as long.
final class BudgetPeriod {
  BudgetPeriod({required this.start, required this.days}) {
    if (days < 1 || days > maxDays) {
      throw ArgumentError.value(days, 'days', 'Not from 1 to $maxDays');
    }
  }

  static const maxDays = 40;

  /// The first day of any one of the periods.
  final LocalDate start;
  final int days;

  /// The period that [date] is in, also when it is before [start].
  DateRange containing(LocalDate date) {
    // Dart's % is never negative.
    final first = date.addDays(-(start.daysUntil(date) % days));
    return DateRange(first, first.addDays(days - 1));
  }

  @override
  bool operator ==(Object other) =>
      other is BudgetPeriod && other.start == start && other.days == days;

  @override
  int get hashCode => Object.hash(start, days);

  @override
  String toString() => '$days days from $start';
}

/// The days that the budgets are for on [today]: those of the calendar month
/// without a [period].
DateRange budgetDays(BudgetPeriod? period, LocalDate today) =>
    period?.containing(today) ??
    DateRange(today.firstOfMonth, today.lastOfMonth);
