import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import '../data/txn_repository.dart';
import 'app_icon.dart';
import 'money_text.dart';
import 'surface_card.dart';

/// The money that came in and went out, side by side.
class FlowSummary extends StatelessWidget {
  const FlowSummary(
    this.totals, {
    super.key,
    required this.inflowLabel,
    required this.outflowLabel,
  });

  final FlowTotals totals;
  final String inflowLabel;
  final String outflowLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final inflow = _Total(
      icon: 'down',
      label: inflowLabel,
      amount: totals.inflow,
      color: tokens.income,
    );
    final outflow = _Total(
      icon: 'up',
      label: outflowLabel,
      amount: totals.outflow,
      color: tokens.ink,
    );

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: isLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [inflow, outflow],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: inflow),
                  VerticalDivider(width: 37, thickness: 1, color: tokens.line),
                  Expanded(child: outflow),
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
