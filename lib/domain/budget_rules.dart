const _nearPercent = 80;
const _overPercent = 100;

enum UsageLevel {
  normal,

  /// At 80% of the budget or more.
  near,

  /// At 100% of the budget or more.
  over,
}

/// Compares in whole numbers, so the limit is hit exactly. A budget of zero,
/// which a tiny budget can round down to, is used up by any spending.
bool _reached(int percent, int spent, int budget) =>
    budget > 0 ? spent * 100 >= budget * percent : spent > 0;

UsageLevel usageLevel(int spent, int budget) {
  if (_reached(_overPercent, spent, budget)) return UsageLevel.over;
  if (_reached(_nearPercent, spent, budget)) return UsageLevel.near;
  return UsageLevel.normal;
}

/// The used part of the budget, rounded to the nearest percent. It never
/// shows 80 or 100 before the limit is really reached: 79.6% is 79.
int usagePercent(int spent, int budget) {
  if (budget <= 0) return spent > 0 ? _overPercent : 0;
  final rounded = (spent * 200 + budget) ~/ (budget * 2);
  for (final limit in const [_nearPercent, _overPercent]) {
    if (rounded == limit && !_reached(limit, spent, budget)) return limit - 1;
  }
  return rounded;
}

/// A budget limit that was just crossed.
final class BudgetAlert {
  const BudgetAlert({
    required this.categoryId,
    required this.threshold,
    required this.spent,
    required this.budget,
  });

  /// Null for the general budget.
  final String? categoryId;

  /// 80 or 100.
  final int threshold;
  final int spent;
  final int budget;
}

/// The limit crossed when spending went from [before] to [after], or null.
///
/// All maps are keyed by category id, with null for the general budget. When
/// several limits were crossed, the highest wins, then the general budget.
BudgetAlert? budgetAlert({
  required Map<String?, int> limits,
  required Map<String?, int> before,
  required Map<String?, int> after,
}) {
  final categoryIds = [null, ...limits.keys.nonNulls];
  for (final threshold in const [_overPercent, _nearPercent]) {
    for (final categoryId in categoryIds) {
      final budget = limits[categoryId];
      if (budget == null) continue;
      final spent = after[categoryId] ?? 0;
      final wasReached = _reached(threshold, before[categoryId] ?? 0, budget);
      if (!wasReached && _reached(threshold, spent, budget)) {
        return BudgetAlert(
          categoryId: categoryId,
          threshold: threshold,
          spent: spent,
          budget: budget,
        );
      }
    }
  }
  return null;
}
