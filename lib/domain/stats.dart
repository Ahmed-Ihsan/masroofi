import '../core/local_date.dart';
import 'period.dart';

const _largestShown = 5;

/// One part of the spending chart.
final class StatSlice {
  const StatSlice({
    required this.categoryIds,
    required this.isOther,
    required this.amount,
    required this.percent,
  });

  /// A single category, or all the grouped ones when [isOther], largest first.
  final List<String> categoryIds;
  final bool isOther;
  final int amount;
  final int percent;
}

/// Spending figures of one period.
final class PeriodStats {
  const PeriodStats({
    required this.total,
    required this.averagePerDay,
    required this.changePercent,
    required this.slices,
  });

  final int total;

  /// Over the days elapsed so far, rounded down.
  final int averagePerDay;

  /// Against the previous period; negative means less was spent. Null when
  /// nothing was spent then, because no percentage exists.
  final int? changePercent;

  /// Largest first, with the "other" slice always last. The percentages add
  /// up to 100.
  final List<StatSlice> slices;
}

/// Splits 100 between [amounts] in whole percents that add up to exactly 100,
/// using the largest remainder method. All zeros when there is nothing.
List<int> apportionPercents(List<int> amounts) {
  final total = _sum(amounts);
  if (total == 0) return List.filled(amounts.length, 0);

  final percents = [for (final amount in amounts) amount * 100 ~/ total];
  final byRemainder = List.generate(amounts.length, (i) => i)
    ..sort((a, b) {
      final order = (amounts[b] * 100 % total).compareTo(
        amounts[a] * 100 % total,
      );
      return order != 0 ? order : a.compareTo(b);
    });
  for (final i in byRemainder.take(100 - _sum(percents))) {
    percents[i]++;
  }
  return percents;
}

/// [previousSpent] is the spending in the period's [comparisonRange].
PeriodStats periodStats({
  required Period period,
  required LocalDate today,
  required Map<String, int> spentByCategory,
  required int previousSpent,
}) {
  final total = _sum(spentByCategory.values);
  final elapsedDays = period.elapsedDays(today);
  return PeriodStats(
    total: total,
    averagePerDay: elapsedDays == 0 ? 0 : total ~/ elapsedDays,
    changePercent: previousSpent == 0
        ? null
        : _roundedPercent(total - previousSpent, previousSpent),
    slices: _slices(spentByCategory),
  );
}

List<StatSlice> _slices(Map<String, int> spentByCategory) {
  final largestFirst =
      spentByCategory.entries.where((entry) => entry.value > 0).toList()
        ..sort((a, b) {
          final order = b.value.compareTo(a.value);
          return order != 0 ? order : a.key.compareTo(b.key);
        });
  final other = largestFirst.skip(_largestShown).toList();

  final parts = [
    for (final entry in largestFirst.take(_largestShown))
      (categoryIds: [entry.key], isOther: false, amount: entry.value),
    if (other.isNotEmpty)
      (
        categoryIds: [for (final entry in other) entry.key],
        isOther: true,
        amount: _sum(other.map((entry) => entry.value)),
      ),
  ];
  final percents = apportionPercents([for (final part in parts) part.amount]);
  return [
    for (final (i, part) in parts.indexed)
      StatSlice(
        categoryIds: part.categoryIds,
        isOther: part.isOther,
        amount: part.amount,
        percent: percents[i],
      ),
  ];
}

/// [part] as a percent of [whole], rounded to the nearest one with halves
/// away from zero.
int _roundedPercent(int part, int whole) =>
    part.sign * ((part.abs() * 200 + whole) ~/ (whole * 2));

int _sum(Iterable<int> values) => values.fold(0, (sum, value) => sum + value);
