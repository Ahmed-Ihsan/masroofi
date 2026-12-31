import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/budget_rules.dart';
import '../../domain/category_budgets.dart';
import '../../domain/daily_allowance.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_screen.dart';
import '../../ui/category_disk.dart';
import '../../ui/load_error.dart';
import '../../ui/money_text.dart';
import '../../ui/page_header.dart';
import '../../ui/pressable.dart';
import '../../ui/progress_bar.dart';
import '../../ui/section_header.dart';
import '../../ui/settings_row.dart';
import '../../ui/surface_card.dart';
import '../txn_form/category_picker_sheet.dart';
import 'budget_note.dart';
import 'budget_providers.dart';
import 'budget_sheet.dart';
import 'period_sheet.dart';

final _cardRadius = BorderRadius.circular(30);

/// The budget of the month and those of the categories.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _add(BuildContext context, BudgetsData data) async {
    final category = await showCategoryPicker(
      context,
      type: CategoryType.expense,
      categories: data.withoutBudget,
      selectedId: null,
      title: context.l10n.chooseCategory,
    );
    if (category == null || !context.mounted) return;
    await showBudgetSheet(context, data, category: category);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AppScreen(
      gap: 18,
      header: SubHeader(l.budgets),
      slivers: [
        for (final section in switch (watchBudgets(ref)) {
          AsyncData(:final value) => _content(context, value, l),
          AsyncError() => [LoadError(() => retryBudgets(ref))],
          // For a moment only.
          _ => const <Widget>[],
        })
          SliverToBoxAdapter(child: section),
      ],
    );
  }

  static String _title(BudgetsData data, AppLocalizations l) =>
      data.period == null
      ? l.budgetOfNamedMonth(monthLabel(data.today, data.today, l.localeName))
      : l.generalBudget;

  List<Widget> _content(
    BuildContext context,
    BudgetsData data,
    AppLocalizations l,
  ) {
    void editMonth() => showBudgetSheet(context, data);
    return [
      if (data.month case final month?)
        _MonthCard(month, title: _title(data, l), onTap: editMonth)
      else
        _NoMonthCard(onTap: editMonth),
      _PeriodRow(data),
      if (data.categories.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            SectionHeader(l.categoryBudgets),
            if (data.categoriesAboveMonth case final above?)
              CategoriesAboveMonthNote(above),
            SurfaceCard(
              child: Column(
                children: [
                  for (final (index, budget) in data.categories.indexed) ...[
                    if (index > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: context.tokens.line,
                      ),
                    _CategoryRow(
                      budget,
                      key: ValueKey(budget.budget.id),
                      onTap: () => showBudgetSheet(
                        context,
                        data,
                        category: budget.category,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      AppButton(
        l.addCategoryBudget,
        () => _add(context, data),
        kind: AppButtonKind.secondary,
        icon: 'plus',
      ),
    ];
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

/// What is left of the budget of the month. Opens it.
class _MonthCard extends ConsumerWidget {
  const _MonthCard(this.month, {required this.title, required this.onTap});

  final DailyAllowance month;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final lang = l.localeName;
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    String money(int minor) => ltrIsolate(formatMinor(minor, decimals));

    final DailyAllowance(
      monthSpent: spent,
      monthBudget: limit,
      monthRemaining: left,
    ) = month;
    final colors = switch (usageLevel(spent, limit)) {
      UsageLevel.normal => tokens.hero,
      UsageLevel.near => tokens.heroOverDay,
      UsageLevel.over => tokens.heroOverMonth,
    };
    final percent = usagePercent(spent, limit);
    final small = _figures(14, 22, FontWeight.w400, colors.ink2);

    return Pressable(
      onTap: onTap,
      borderRadius: _cardRadius,
      child: Ink(
        decoration: BoxDecoration(color: colors.bg, borderRadius: _cardRadius),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appText(16, 26, FontWeight.w500, colors.ink),
                  ),
                ),
                // Drawn as a button, but the whole card is one.
                Semantics(
                  label: l.editMonthBudget,
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.track,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(
                      'edit',
                      size: 20,
                      color: colors.ink,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              children: [
                MoneyText(
                  left.abs(),
                  style: appText(40, 50, FontWeight.w600, colors.ink),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    left < 0 ? l.aboveBudget : l.leftOfBudget,
                    style: appText(16, 26, FontWeight.w500, colors.ink),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ProgressBar(
                percent: percent,
                color: colors.fill,
                track: colors.track,
                height: 14,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(l.spentOf(money(spent), money(limit)), style: small),
                Text(ltrIsolate('$percent%'), style: small),
              ],
            ),
            if (month.firstMonth case final days?)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(rangeLabel(days, lang), style: small),
                  Text(
                    l.fullBudgetStarts(
                      plainDayLabel(days.end.addDays(1), lang),
                    ),
                    style: small,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// The days the budgets are for. Opens the sheet that changes them.
class _PeriodRow extends StatelessWidget {
  const _PeriodRow(this.data);

  final BudgetsData data;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    child: SettingsRow(
      icon: 'calendar',
      label: context.l10n.budgetPeriod,
      hint: periodText(data.period, data.today, context.l10n),
      isLast: true,
      onTap: () => showPeriodSheet(context),
    ),
  );
}

/// In place of [_MonthCard] when there is no budget for the month.
class _NoMonthCard extends StatelessWidget {
  const _NoMonthCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.tokens.hero;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.bg, borderRadius: _cardRadius),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              l.setBudgetPrompt,
              style: appText(20, 32, FontWeight.w600, colors.ink),
            ),
            AppButton(l.setBudget, onTap, kind: AppButtonKind.hero),
          ],
        ),
      ),
    );
  }
}

/// How much of the budget of a category is used. Opens it.
class _CategoryRow extends ConsumerWidget {
  const _CategoryRow(this.budget, {super.key, required this.onTap});

  final CategoryBudget budget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    String money(int minor) => ltrIsolate(formatMinor(minor, decimals));

    final CategoryBudget(:category, :spent, :limit, :percent) = budget;
    final color = switch (budget.level) {
      UsageLevel.normal => tokens.accent,
      UsageLevel.near => tokens.warn,
      UsageLevel.over => tokens.danger,
    };
    final rest = money((limit - spent).abs());
    final small = _figures(13, 20, FontWeight.w400, tokens.ink2);

    return Pressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 88),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              CategoryDisk(icon: category.icon, color: category.color),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Text(
                            categoryName(category, l),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appText(15, 23, FontWeight.w500, tokens.ink),
                          ),
                        ),
                        Text(
                          ltrIsolate('$percent%'),
                          style: _figures(15, 23, FontWeight.w600, color),
                        ),
                      ],
                    ),
                    ProgressBar(percent: percent, color: color),
                    // On two lines when there is no room for one.
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(
                          l.amountOf(money(spent), money(limit)),
                          style: small,
                        ),
                        Text(
                          spent > limit
                              ? l.budgetOverBy(rest)
                              : l.budgetLeft(rest),
                          style: small,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
