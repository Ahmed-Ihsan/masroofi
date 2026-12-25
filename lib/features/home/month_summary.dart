import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../data/txn_repository.dart';
import '../../ui/app_icon.dart';
import '../../ui/money_text.dart';
import '../../ui/surface_card.dart';

/// The income and spending of the month, side by side.
class MonthSummary extends StatelessWidget {
  const MonthSummary(this.totals, {super.key});

  final FlowTotals totals;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    final income = _Total(
      icon: 'down',
      label: l.incomeOfMonth,
      amount: totals.inflow,
      color: tokens.income,
    );
    final spending = _Total(
      icon: 'up',
      label: l.expenseOfMonth,
      amount: totals.outflow,
      color: tokens.ink,
    );

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: isLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [income, spending],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: income),
                  VerticalDivider(width: 37, thickness: 1, color: tokens.line),
                  Expanded(child: spending),
                ],
              ),
            ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });

  final String icon;
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ink2 = context.tokens.ink2;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            spacing: 6,
            children: [
              AppIcon(icon, size: 16, color: ink2, strokeWidth: 2.2),
              Flexible(
                child: Text(
                  label,
                  style: appText(13, 20, FontWeight.w400, ink2),
                ),
              ),
            ],
          ),
          MoneyText(amount, style: appText(20, 30, FontWeight.w600, color)),
        ],
      ),
    );
  }
}
