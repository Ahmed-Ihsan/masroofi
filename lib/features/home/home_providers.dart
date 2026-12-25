import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/local_date.dart';
import '../../data/txn_repository.dart';
import '../../domain/budget_rules.dart';
import '../../domain/daily_allowance.dart';
import '../../domain/models.dart';

const _recentCount = 5;
const _nearCount = 3;

/// This month up to today. A later day, possible after the phone's clock was
/// moved back, does not count until it comes.
final _monthToDateProvider = Provider<DateRange>((ref) {
  final today = ref.watch(todayProvider);
  return DateRange(today.firstOfMonth, today);
});

final _spentByDayProvider = StreamProvider<Map<LocalDate, int>>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchSpentByDay(ref.watch(_monthToDateProvider)),
);

final _spentByCategoryProvider = StreamProvider<Map<String, int>>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchSpentByCategory(ref.watch(_monthToDateProvider)),
);

final _monthTotalsProvider = StreamProvider<FlowTotals>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchTotals(ref.watch(_monthToDateProvider)),
);

final _recentTxnsProvider = StreamProvider<List<Txn>>(
  (ref) => ref.watch(txnRepositoryProvider).watch(limit: _recentCount),
);

/// The budget of a category that is at 80% or more.
@immutable
final class NearBudget {
  const NearBudget({
    required this.category,
    required this.spent,
    required this.limit,
  });

  final TxnCategory category;
  final int spent;
  final int limit;

  int get percent => usagePercent(spent, limit);
  bool get isOver => usageLevel(spent, limit) == UsageLevel.over;
}

/// Everything the main page shows.
@immutable
final class HomeData {
  const HomeData({
    required this.allowance,
    required this.strip,
    required this.totals,
    required this.nearBudgets,
    required this.recent,
  });

  /// Null without a general budget.
  final DailyAllowance? allowance;

  /// One bar for each day of the month.
  final List<DayBar> strip;
  final FlowTotals totals;
  final List<NearBudget> nearBudgets;

  /// The last transactions of any month, newest first.
  final List<Txn> recent;
}

/// Loading until every part is read, so that the page never asks for a budget
/// or a first expense that is already there.
///
/// Not a provider of its own: when one that combines streams rebuilds, Riverpod
/// pauses and resumes them, and Drift runs a failed query again on each resume.
/// A failed read would then repeat without end and freeze the app.
AsyncValue<HomeData> watchHome(WidgetRef ref) {
  final budgets = ref.watch(budgetsProvider);
  final categories = ref.watch(categoriesProvider);
  final spentByDay = ref.watch(_spentByDayProvider);
  final spentByCategory = ref.watch(_spentByCategoryProvider);
  final totals = ref.watch(_monthTotalsProvider);
  final recent = ref.watch(_recentTxnsProvider);

  final parts = [
    budgets,
    categories,
    spentByDay,
    spentByCategory,
    totals,
    recent,
    // For the names in the rows.
    ref.watch(walletsProvider),
  ];
  for (final part in parts) {
    if (part.hasError) return AsyncError(part.error!, part.stackTrace!);
  }
  if (!parts.every((part) => part.hasValue)) return const AsyncLoading();

  final today = ref.watch(todayProvider);
  final allowance = dailyAllowance(
    general: budgets.requireValue
        .where((budget) => budget.categoryId == null)
        .firstOrNull,
    spentByDay: spentByDay.requireValue,
    today: today,
  );
  return AsyncData(
    HomeData(
      allowance: allowance,
      strip: allowance == null
          ? List.filled(today.daysInMonth, const DayBar(DayBarKind.future))
          : monthStrip(
              allowance: allowance,
              spentByDay: spentByDay.requireValue,
              today: today,
            ),
      totals: totals.requireValue,
      nearBudgets: _nearBudgets(
        budgets.requireValue,
        categories.requireValue,
        spentByCategory.requireValue,
      ),
      recent: recent.requireValue,
    ),
  );
}

/// Reads everything again after an error.
void retryHome(WidgetRef ref) => ref
  ..invalidate(budgetsProvider)
  ..invalidate(categoriesProvider)
  ..invalidate(walletsProvider)
  ..invalidate(_spentByDayProvider)
  ..invalidate(_spentByCategoryProvider)
  ..invalidate(_monthTotalsProvider)
  ..invalidate(_recentTxnsProvider);

/// The most used first. Without those of archived categories.
List<NearBudget> _nearBudgets(
  List<Budget> budgets,
  List<TxnCategory> categories,
  Map<String, int> spentByCategory,
) {
  final limits = {
    for (final budget in budgets) ?budget.categoryId: budget.amount,
  };
  final near = [
    for (final category in categories)
      if (limits[category.id] case final limit? when !category.archived)
        NearBudget(
          category: category,
          spent: spentByCategory[category.id] ?? 0,
          limit: limit,
        ),
  ].where((b) => usageLevel(b.spent, b.limit) != UsageLevel.normal).toList();
  near.sort((a, b) {
    final byPercent = b.percent.compareTo(a.percent);
    return byPercent != 0
        ? byPercent
        : a.category.sortOrder.compareTo(b.category.sortOrder);
  });
  return near.take(_nearCount).toList();
}
