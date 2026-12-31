import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/daily_allowance.dart';
import '../../ui/app_button.dart';
import '../../ui/money_text.dart';
import '../../ui/pressable.dart';
import 'month_strip_view.dart';

final _radius = BorderRadius.circular(30);

/// How much can still be spent today. Opens the budgets.
class AllowanceCard extends ConsumerWidget {
  const AllowanceCard(this.allowance, this.strip, {super.key});

  final DailyAllowance allowance;
  final List<DayBar> strip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    String money(int minor) => ltrIsolate(formatMinor(minor, decimals));

    final a = allowance;
    final monthLeft = l.leftThisMonth(
      money(a.monthRemaining),
      plainDayLabel(a.period.end, l.localeName),
    );
    final (colors, title, detail, left) = switch (a.state) {
      AllowanceState.available => (
        tokens.hero,
        l.canSpendToday,
        switch (a.firstMonth) {
          null => l.spentOfShare(money(a.spentToday), money(a.todayShare)),
          final days => l.firstBudgetRange(rangeLabel(days, l.localeName)),
        },
        monthLeft,
      ),
      AllowanceState.overDay => (
        tokens.heroOverDay,
        l.overDayBy,
        l.spentOf(money(a.spentToday), money(a.todayShare)),
        switch (a.tomorrowShare) {
          null => monthLeft,
          final share => l.tomorrowShare(money(share)),
        },
      ),
      AllowanceState.overMonth => (
        tokens.heroOverMonth,
        l.overMonthBy,
        l.spentOf(money(a.monthSpent), money(a.monthBudget)),
        l.nothingLeft,
      ),
    };
    final footer = _figures(14, 22, FontWeight.w500, colors.ink);

    return Pressable(
      onTap: () => context.push<void>('/budgets'),
      borderRadius: _radius,
      child: Ink(
        decoration: BoxDecoration(color: colors.bg, borderRadius: _radius),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: appText(16, 26, FontWeight.w500, colors.ink),
                ),
                MoneyText(
                  a.headline,
                  showCurrency: true,
                  currencySize: 20,
                  style: appText(
                    58,
                    68,
                    FontWeight.w600,
                    colors.ink,
                  ).copyWith(letterSpacing: -1.5),
                ),
                Text(
                  detail,
                  style: _figures(14, 22, FontWeight.w400, colors.ink2),
                ),
              ],
            ),
            MonthStripView(strip, colors, days: a.period),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(left, style: footer),
                Text(l.daysLeft(a.daysLeft), style: footer),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Text with digits of equal width.
TextStyle _figures(
  double size,
  double lineHeight,
  FontWeight weight,
  Color color,
) => appText(
  size,
  lineHeight,
  weight,
  color,
).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// In place of [AllowanceCard] when there is no general budget.
class NoBudgetCard extends StatelessWidget {
  const NoBudgetCard(this.strip, {super.key});

  final List<DayBar> strip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.tokens.hero;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.bg, borderRadius: _radius),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.setBudgetPrompt,
                style: appText(24, 38, FontWeight.w600, colors.ink),
              ),
            ),
            MonthStripView.empty(strip, colors),
            AppButton(
              l.setBudget,
              () => context.push<void>('/budgets'),
              kind: AppButtonKind.hero,
            ),
          ],
        ),
      ),
    );
  }
}
