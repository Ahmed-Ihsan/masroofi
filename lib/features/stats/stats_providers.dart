import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/local_date.dart';
import '../../domain/models.dart';
import '../../domain/period.dart';
import '../../domain/stats.dart';

final _spentByCategoryProvider = StreamProvider.autoDispose
    .family<Map<String, int>, DateRange>(
      (ref, range) =>
          ref.watch(txnRepositoryProvider).watchSpentByCategory(range),
    );

/// Everything the statistics page shows of one period.
@immutable
final class StatsData {
  const StatsData({
    required this.period,
    required this.stats,
    required this.comparedWith,
    required this.spentByCategory,
    required this.categories,
  });

  final Period period;
  final PeriodStats stats;

  /// The days of the period before that [PeriodStats.changePercent] is about.
  final DateRange comparedWith;
  final Map<String, int> spentByCategory;

  /// By id, with at least those in [stats].
  final Map<String, TxnCategory> categories;
}

/// Loading until every part is read. Watched from the page and not from a
/// provider, for the reason given at `watchHome`.
///
/// [period] has begun. Its days after today, possible after the phone's clock
/// was moved back, do not count until they come.
AsyncValue<StatsData> watchStats(WidgetRef ref, Period period) {
  final today = ref.watch(todayProvider);
  final range = period.range;
  final comparedWith = comparisonRange(period, today);

  final spent = ref.watch(
    _spentByCategoryProvider(
      range.contains(today) ? DateRange(range.start, today) : range,
    ),
  );
  final spentBefore = ref.watch(_spentByCategoryProvider(comparedWith));
  final categories = ref.watch(categoriesProvider);

  final parts = [spent, spentBefore, categories];
  for (final part in parts) {
    if (part.hasError) return AsyncError(part.error!, part.stackTrace!);
  }
  if (!parts.every((part) => part.hasValue)) return const AsyncLoading();

  final spentByCategory = spent.requireValue;
  final categoriesById = {
    for (final category in categories.requireValue) category.id: category,
  };
  // A category may arrive a moment after its first transaction.
  if (!spentByCategory.keys.every(categoriesById.containsKey)) {
    return const AsyncLoading();
  }
  return AsyncData(
    StatsData(
      period: period,
      stats: periodStats(
        period: period,
        today: today,
        spentByCategory: spentByCategory,
        previousSpent: spentBefore.requireValue.values.fold(
          0,
          (sum, amount) => sum + amount,
        ),
      ),
      comparedWith: comparedWith,
      spentByCategory: spentByCategory,
      categories: categoriesById,
    ),
  );
}

/// Reads everything again after an error.
void retryStats(WidgetRef ref) => ref
  ..invalidate(_spentByCategoryProvider)
  ..invalidate(categoriesProvider);
