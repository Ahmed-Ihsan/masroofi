import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/category_name.dart';
import '../app/providers.dart';
import '../core/context.dart';
import '../core/money.dart';
import '../domain/budget_rules.dart';
import 'toast.dart';

/// Reports a saved transaction, or the budget limit it crossed.
///
/// Call it before closing the page: the message stays, but [context] does not.
void showSaveResult(BuildContext context, BudgetAlert? alert) {
  final l = context.l10n;
  if (alert == null) return showToast(context, l.saved);

  final router = GoRouter.of(context);
  showToast(
    context,
    _alertText(context, alert),
    icon: 'alert',
    action: ToastAction(l.budgetLink, () => router.push<void>('/budgets')),
  );
}

String _alertText(BuildContext context, BudgetAlert alert) {
  final l = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final category = container
      .read(categoriesProvider)
      .value
      ?.where((c) => c.id == alert.categoryId)
      .firstOrNull;
  final budget = category == null
      ? l.budgetOfMonth
      : l.budgetOfCategory(categoryName(category, l));

  final BudgetAlert(:spent, budget: limit) = alert;
  if (spent < limit) {
    // Isolated with its sign, which would jump to the other side in Arabic.
    final percent = ltrIsolate('${usagePercent(spent, limit)}%');
    return l.budgetNear(percent, budget);
  }
  if (spent == limit) return l.budgetReached(budget);
  final decimals = container.read(activeCurrencyProvider)?.decimals ?? 0;
  return l.budgetOver(budget, ltrIsolate(formatMinor(spent - limit, decimals)));
}
