import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../data/txn_repository.dart';
import '../../domain/budget_rules.dart';
import '../../domain/category_budgets.dart';
import '../../domain/daily_allowance.dart';
import '../../domain/models.dart';

const _recentCount = 5;
const _nearCount = 3;

final _monthTotalsProvider = StreamProvider<FlowTotals>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchTotals(ref.watch(periodToDateProvider)),
);

final _recentTxnsProvider = StreamProvider<List<Txn>>(
  (ref) => ref.watch(txnRepositoryProvider).watch(limit: _recentCount),
);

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

  /// One bar for each day of the period.
  final List<DayBar> strip;
  final FlowTotals totals;

  /// The first few at 80% or more.
  final List<CategoryBudget> nearBudgets;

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
  final spentByDay = ref.watch(periodSpentByDayProvider);
  final spentByCategory = ref.watch(periodSpentByCategoryProvider);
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
    period: ref.watch(currentSettingsProvider.select((s) => s.budgetPeriod)),
  );
  return AsyncData(
    HomeData(
      allowance: allowance,
      strip: allowance == null
          ? List.filled(
              ref.watch(budgetDaysProvider).days,
              const DayBar(DayBarKind.future),
            )
          : monthStrip(
              allowance: allowance,
              spentByDay: spentByDay.requireValue,
              today: today,
            ),
      totals: totals.requireValue,
      nearBudgets: categoryBudgets(
        budgets: budgets.requireValue,
        categories: categories.requireValue,
        spentByCategory: spentByCategory.requireValue,
      ).where((b) => b.level != UsageLevel.normal).take(_nearCount).toList(),
      recent: recent.requireValue,
    ),
  );
}

/// Reads everything again after an error.
void retryHome(WidgetRef ref) => ref
  ..invalidate(budgetsProvider)
  ..invalidate(categoriesProvider)
  ..invalidate(walletsProvider)
  ..invalidate(periodSpentByDayProvider)
  ..invalidate(periodSpentByCategoryProvider)
  ..invalidate(_monthTotalsProvider)
  ..invalidate(_recentTxnsProvider);
