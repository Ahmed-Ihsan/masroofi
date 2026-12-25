import 'budget_rules.dart';
import 'models.dart';

/// The budget of a category, and what was spent of it this month.
final class CategoryBudget {
  const CategoryBudget({
    required this.budget,
    required this.category,
    required this.spent,
  });

  final Budget budget;
  final TxnCategory category;
  final int spent;

  int get limit => budget.amount;
  int get percent => usagePercent(spent, limit);
  UsageLevel get level => usageLevel(spent, limit);
}

/// The budgets of [categories], the most used first and then as the user
/// ordered them. Without those of archived categories.
List<CategoryBudget> categoryBudgets({
  required List<Budget> budgets,
  required List<TxnCategory> categories,
  required Map<String, int> spentByCategory,
}) {
  final byCategory = {for (final budget in budgets) ?budget.categoryId: budget};
  return [
    for (final category in categories)
      if (byCategory[category.id] case final budget? when !category.archived)
        CategoryBudget(
          budget: budget,
          category: category,
          spent: spentByCategory[category.id] ?? 0,
        ),
  ]..sort((a, b) {
    final byPercent = b.percent.compareTo(a.percent);
    return byPercent != 0
        ? byPercent
        : a.category.sortOrder.compareTo(b.category.sortOrder);
  });
}
