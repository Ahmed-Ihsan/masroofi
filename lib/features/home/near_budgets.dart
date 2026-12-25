import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/budget_rules.dart';
import '../../domain/category_budgets.dart';
import '../../ui/category_disk.dart';
import '../../ui/pressable.dart';
import '../../ui/section_header.dart';

/// Up to three categories that used most of their budget, or passed it.
class NearBudgets extends StatelessWidget {
  const NearBudgets(this.budgets, {super.key});

  static const _columns = 3;

  final List<CategoryBudget> budgets;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      SectionHeader(context.l10n.nearBudgets),
      if (isLargeText(context))
        for (final budget in budgets) _NearCard(budget)
      else
        Row(
          spacing: 10,
          children: [
            for (final budget in budgets) Expanded(child: _NearCard(budget)),
            // One or two cards stay as narrow as three.
            for (var i = budgets.length; i < _columns; i++) const Spacer(),
          ],
        ),
    ],
  );
}

class _NearCard extends ConsumerWidget {
  const _NearCard(this.budget);

  final CategoryBudget budget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    final CategoryBudget(:category, :spent, :limit) = budget;
    final difference = ltrIsolate(formatMinor((limit - spent).abs(), decimals));
    final radius = BorderRadius.circular(22);

    return Pressable(
      onTap: () => context.push<void>('/budgets'),
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(color: tokens.s1, borderRadius: radius),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 6,
              children: [
                CategoryDisk(
                  icon: category.icon,
                  color: category.color,
                  size: 34,
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      ltrIsolate('${budget.percent}%'),
                      style: appText(
                        15,
                        24,
                        FontWeight.w600,
                        budget.level == UsageLevel.over
                            ? tokens.danger
                            : tokens.warn,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  categoryName(category, l),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(13, 20, FontWeight.w500, tokens.ink),
                ),
                // An amount is never cut, so it shrinks instead.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    spent > limit
                        ? l.budgetOverBy(difference)
                        : l.budgetLeft(difference),
                    style: appText(12, 18, FontWeight.w400, tokens.ink2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
