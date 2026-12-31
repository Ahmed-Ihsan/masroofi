import 'dart:math';

import '../core/local_date.dart';
import 'budget_period.dart';
import 'models.dart';

enum AllowanceState {
  /// Within today's share.
  available,

  /// Past today's share, but within the month's budget.
  overDay,

  /// Past the month's budget.
  overMonth,
}

/// How much can still be spent today, and the figures behind it. All amounts
/// are in the smallest currency unit.
///
/// "Month" here is [period], which the user may have set to other days.
final class DailyAllowance {
  const DailyAllowance({
    required this.period,
    required this.state,
    required this.headline,
    required this.monthBudget,
    required this.monthSpent,
    required this.todayShare,
    required this.spentToday,
    required this.daysLeft,
    required this.tomorrowShare,
    required this.firstMonth,
  });

  /// All days of the budget, also those before it started.
  final DateRange period;

  final AllowanceState state;

  /// What is left of today's share, or how far spending is over it or over
  /// the month's budget, depending on [state]. Never negative.
  final int headline;

  final int monthBudget;

  /// Spending from the budget's start this month up to and including today.
  final int monthSpent;

  /// Zero or less when earlier days used up the month's budget.
  final int todayShare;
  final int spentToday;

  /// Including today.
  final int daysLeft;

  /// Tomorrow's share if nothing more is spent today. Null on the last day of
  /// the month. Only meaningful while the month's budget is not passed.
  final int? tomorrowShare;

  /// The days covered by a budget that started partway through this month, or
  /// null when it covers the whole month.
  final DateRange? firstMonth;

  int get monthRemaining => monthBudget - monthSpent;
}

/// The day the budget counts from. A start after [today] means the phone's
/// clock was moved back, so the budget is treated as starting today.
LocalDate _effectiveStart(Budget general, LocalDate today) =>
    general.startDate.isAfter(today) ? today : general.startDate;

/// The part of this month the budget covers when it started after day 1.
/// A [period] the user chose is always covered in full.
DateRange? _firstMonth(Budget general, LocalDate today, BudgetPeriod? period) {
  if (period != null) return null;
  final start = _effectiveStart(general, today);
  final startsThisMonth = !start.isBefore(today.firstOfMonth);
  if (!startsThisMonth || start.day == 1) return null;
  return DateRange(start, today.lastOfMonth);
}

/// The general budget for the month of [today]. In its first month it is
/// reduced to the days that remained when it started.
int monthBudgetFor(Budget general, LocalDate today, {BudgetPeriod? period}) {
  final firstMonth = _firstMonth(general, today, period);
  if (firstMonth == null) return general.amount;
  return general.amount * firstMonth.days ~/ today.daysInMonth;
}

/// The days of this month, up to [today], whose spending counts against the
/// general budget.
DateRange countedDays(
  Budget general,
  LocalDate today, {
  BudgetPeriod? period,
}) => DateRange(
  (_firstMonth(general, today, period) ?? budgetDays(period, today)).start,
  today,
);

/// Null when there is no [general] budget. [spentByDay] may include days
/// outside the current month; they are ignored. Without a [period], the budget
/// is for the calendar month.
DailyAllowance? dailyAllowance({
  required Budget? general,
  required Map<LocalDate, int> spentByDay,
  required LocalDate today,
  BudgetPeriod? period,
}) {
  if (general == null) return null;

  final days = budgetDays(period, today);
  final counted = countedDays(general, today, period: period);
  final monthSpent = spentByDay.entries
      .where((entry) => counted.contains(entry.key))
      .fold(0, (sum, entry) => sum + entry.value);
  final spentToday = spentByDay[today] ?? 0;

  final monthBudget = monthBudgetFor(general, today, period: period);
  final daysLeft = today.daysUntil(days.end) + 1;
  final remainingBeforeToday = monthBudget - (monthSpent - spentToday);
  final todayShare = remainingBeforeToday ~/ daysLeft;

  final AllowanceState state;
  final int headline;
  if (monthSpent > monthBudget) {
    state = AllowanceState.overMonth;
    headline = monthSpent - monthBudget;
  } else if (spentToday > todayShare) {
    state = AllowanceState.overDay;
    headline = spentToday - todayShare;
  } else {
    state = AllowanceState.available;
    headline = todayShare - spentToday;
  }

  return DailyAllowance(
    period: days,
    state: state,
    headline: headline,
    monthBudget: monthBudget,
    monthSpent: monthSpent,
    todayShare: todayShare,
    spentToday: spentToday,
    daysLeft: daysLeft,
    tomorrowShare: daysLeft == 1
        ? null
        : (monthBudget - monthSpent) ~/ (daysLeft - 1),
    firstMonth: _firstMonth(general, today, period),
  );
}

enum DayBarKind {
  /// Before the budget's start in its first month.
  inactive,
  past,
  today,
  future,
}

/// One day in the month strip.
final class DayBar {
  const DayBar(this.kind, {this.fraction = 0, this.clipped = false});

  final DayBarKind kind;

  /// How much of the bar is filled, from 0 to 1.
  final double fraction;

  /// Whether the day's spending is higher than the bar can show.
  final bool clipped;
}

/// One bar for each day of the month of [today]. Past days are drawn against
/// twice today's share, and today against the share itself.
List<DayBar> monthStrip({
  required DailyAllowance allowance,
  required Map<LocalDate, int> spentByDay,
  required LocalDate today,
}) {
  final start = allowance.firstMonth?.start ?? allowance.period.start;
  final share = allowance.todayShare;

  // Without a positive share to measure against, the highest day is full.
  final highest = [
    for (var day = start; !day.isAfter(today); day = day.addDays(1))
      spentByDay[day] ?? 0,
  ].reduce(max);
  final pastScale = share > 0 ? share * 2 : highest;
  final todayScale = share > 0 ? share : highest;

  DayBar bar(LocalDate day) {
    if (day.isBefore(start)) return const DayBar(DayBarKind.inactive);
    if (day.isAfter(today)) return const DayBar(DayBarKind.future);
    final spent = spentByDay[day] ?? 0;
    if (day == today) {
      return DayBar(DayBarKind.today, fraction: _fill(spent, todayScale));
    }
    return DayBar(
      DayBarKind.past,
      fraction: _fill(spent, pastScale),
      clipped: spent > pastScale,
    );
  }

  return [
    for (var i = 0; i < allowance.period.days; i++)
      bar(allowance.period.start.addDays(i)),
  ];
}

double _fill(int spent, int scale) => scale == 0 ? 0 : min(spent / scale, 1);
