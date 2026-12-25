import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';
import '../../ui/page_header.dart';
import '../../ui/section_header.dart';
import '../../ui/surface_card.dart';
import '../../ui/txn_row.dart';
import 'allowance_card.dart';
import 'home_providers.dart';
import 'month_summary.dart';
import 'near_budgets.dart';

/// The main page: what can be spent today, and how the month is going.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = watchHome(ref);
    return AppScreen(
      gap: 18,
      header: PageHeader(
        l.appName,
        monthYearLabel(ref.watch(todayProvider), l.localeName),
        action: CircleButton(
          'gear',
          l.settings,
          () => context.push<void>('/settings'),
        ),
      ),
      slivers: switch (home) {
        AsyncData(:final value) => _content(value),
        AsyncError() => [
          SliverToBoxAdapter(child: _LoadError(() => retryHome(ref))),
        ],
        // For a moment only.
        _ => const [],
      },
    );
  }

  List<Widget> _content(HomeData home) => [
    SliverToBoxAdapter(
      child: switch (home.allowance) {
        null => NoBudgetCard(home.strip),
        final allowance => AllowanceCard(allowance, home.strip),
      },
    ),
    SliverToBoxAdapter(child: MonthSummary(home.totals)),
    if (home.nearBudgets.isNotEmpty)
      SliverToBoxAdapter(child: NearBudgets(home.nearBudgets)),
    if (home.recent.isEmpty)
      _FirstTxnHint(showIcon: home.allowance == null)
    else
      SliverToBoxAdapter(child: _RecentTxns(home.recent)),
  ];
}

class _RecentTxns extends StatelessWidget {
  const _RecentTxns(this.txns);

  final List<Txn> txns;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      SectionHeader(
        context.l10n.recentTxns,
        link: context.l10n.seeAll,
        onLink: () => context.go('/activity'),
      ),
      SurfaceCard(
        child: Column(
          children: [
            for (final (index, txn) in txns.indexed)
              TxnRow(
                txn,
                key: ValueKey(txn.id),
                showDay: true,
                isLast: index == txns.length - 1,
                onTap: () => context.push<void>('/txn/${txn.id}'),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Before the first transaction. In the middle of the space that is left.
class _FirstTxnHint extends StatelessWidget {
  const _FirstTxnHint({required this.showIcon});

  /// Only where the card above is short enough to leave room for it.
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ink2 = context.tokens.ink2;
    final endSpace = 24 + MediaQuery.paddingOf(context).bottom;
    return SliverLayoutBuilder(
      builder: (_, constraints) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: max(
              0,
              constraints.viewportMainAxisExtent -
                  constraints.precedingScrollExtent -
                  endSpace,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: showIcon ? 8 : 4,
            children: [
              if (showIcon)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AppIcon(
                    'list',
                    size: 40,
                    color: ink2,
                    strokeWidth: 1.6,
                  ),
                ),
              Semantics(
                header: true,
                child: Text(
                  l.firstTxnTitle,
                  textAlign: TextAlign.center,
                  style: appText(20, 32, FontWeight.w600),
                ),
              ),
              Text(
                l.firstTxnBody,
                textAlign: TextAlign.center,
                style: appText(15, 26, FontWeight.w400, ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError(this.onRetry);

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 40),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Text(
          context.l10n.openFailedTitle,
          textAlign: TextAlign.center,
          style: appText(16, 26, FontWeight.w400, context.tokens.ink2),
        ),
        AppButton(context.l10n.retry, onRetry),
      ],
    ),
  );
}
