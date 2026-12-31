import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/local_date.dart';
import '../../domain/budget_period.dart';
import '../../domain/category_budgets.dart';
import '../../domain/daily_allowance.dart';
import '../../domain/models.dart';

/// Everything the budgets page and its sheet show.
@immutable
final class BudgetsData {
  const BudgetsData({
    required this.today,
    required this.period,
    required this.general,
    required this.categories,
    required this.withoutBudget,
    required this._spentByDay,
    required this._spentByCategory,
  });

  final LocalDate today;

  /// Null for the calendar month.
  final BudgetPeriod? period;

  /// Null when there is no budget for the whole month.
  final Budget? general;

  /// The most used first. Without those of archived categories.
  final List<CategoryBudget> categories;

  /// The active expense categories that can still get one.
  final List<TxnCategory> withoutBudget;

  final Map<LocalDate, int> _spentByDay;
  final Map<String, int> _spentByCategory;

  int spentOn(TxnCategory category) => _spentByCategory[category.id] ?? 0;

  /// The month under the general budget, or null without one.
  DailyAllowance? get month => _monthOf(general);

  /// The month if the general budget were [amount]. A new one starts today.
  DailyAllowance monthWith(int amount) => _monthOf(
    Budget(
      id: '',
      categoryId: null,
      amount: amount,
      startDate: general?.startDate ?? today,
    ),
  )!;

  DailyAllowance? _monthOf(Budget? budget) => dailyAllowance(
    general: budget,
    spentByDay: _spentByDay,
    today: today,
    period: period,
  );

  /// The category budgets together, when they are above the one of the month.
  /// Compared in full: its first month is only a part of it.
  ({int sum, int total})? get categoriesAboveMonth =>
      _above(_categorySum, general?.amount);

  /// The same if the budget of [category], or the general one without it, were
  /// [amount].
  ({int sum, int total})? categoriesAboveMonthWith(
    TxnCategory? category,
    int amount,
  ) {
    if (category == null) return _above(_categorySum, amount);
    final before = categories
        .where((b) => b.category.id == category.id)
        .firstOrNull;
    return _above(
      _categorySum - (before?.limit ?? 0) + amount,
      general?.amount,
    );
  }

  int get _categorySum => categories.fold(0, (sum, b) => sum + b.limit);

  static ({int sum, int total})? _above(int sum, int? total) =>
      total == null || sum <= total ? null : (sum: sum, total: total);
}

/// Loading until every part is read. Not a provider of its own, for the reason
/// given at `watchHome`.
AsyncValue<BudgetsData> watchBudgets(WidgetRef ref) {
  final budgets = ref.watch(budgetsProvider);
  final categories = ref.watch(categoriesProvider);
  final spentByDay = ref.watch(periodSpentByDayProvider);
  final spentByCategory = ref.watch(periodSpentByCategoryProvider);

  final parts = [budgets, categories, spentByDay, spentByCategory];
  for (final part in parts) {
    if (part.hasError) return AsyncError(part.error!, part.stackTrace!);
  }
  if (!parts.every((part) => part.hasValue)) return const AsyncLoading();

  final budgeted = {
    for (final budget in budgets.requireValue) budget.categoryId,
  };
  return AsyncData(
    BudgetsData(
      today: ref.watch(todayProvider),
      period: ref.watch(currentSettingsProvider.select((s) => s.budgetPeriod)),
      general: budgets.requireValue
          .where((budget) => budget.categoryId == null)
          .firstOrNull,
      categories: categoryBudgets(
        budgets: budgets.requireValue,
        categories: categories.requireValue,
        spentByCategory: spentByCategory.requireValue,
      ),
      withoutBudget: [
        for (final category in categories.requireValue)
          if (category.type == CategoryType.expense &&
              !category.archived &&
              !budgeted.contains(category.id))
            category,
      ],
      spentByDay: spentByDay.requireValue,
      spentByCategory: spentByCategory.requireValue,
    ),
  );
}

/// Reads everything again after an error.
void retryBudgets(WidgetRef ref) => ref
  ..invalidate(budgetsProvider)
  ..invalidate(categoriesProvider)
  ..invalidate(periodSpentByDayProvider)
  ..invalidate(periodSpentByCategoryProvider);
