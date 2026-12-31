import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/l10n/app_localizations.dart';
import '../../domain/models.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';
import '../../ui/empty_sliver.dart';
import '../../ui/flow_summary.dart';
import '../../ui/load_error.dart';
import '../../ui/page_header.dart';
import '../../ui/section_header.dart';
import '../../ui/surface_card.dart';
import '../../ui/txn_row.dart';
import 'allowance_card.dart';
import 'home_providers.dart';
import 'near_budgets.dart';

/// The main page: what can be spent today, and how the month is going.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = watchHome(ref);
    final today = ref.watch(todayProvider);
    final period = ref.watch(periodWordProvider);
    final days = ref.watch(budgetDaysProvider);
    return AppScreen(
      gap: 18,
      header: PageHeader(
        l.appName,
        // The days that the figures below are for.
        period == 'custom'
            ? rangeLabel(days, l.localeName, today: today)
            : monthYearLabel(today, l.localeName),
        action: CircleButton(
          'gear',
          l.settings,
          () => context.push<void>('/settings'),
        ),
      ),
      slivers: switch (home) {
        AsyncData(:final value) => _content(value, l, period),
        AsyncError() => [
          SliverToBoxAdapter(child: LoadError(() => retryHome(ref))),
        ],
        // For a moment only.
        _ => const [],
      },
    );
  }

  List<Widget> _content(HomeData home, AppLocalizations l, String period) => [
    SliverToBoxAdapter(
      child: switch (home.allowance) {
        null => NoBudgetCard(home.strip),
        final allowance => AllowanceCard(allowance, home.strip),
      },
    ),
    SliverToBoxAdapter(
      child: FlowSummary(
        home.totals,
        inflowLabel: l.incomeOfMonth(period),
        outflowLabel: l.expenseOfMonth(period),
      ),
    ),
    if (home.nearBudgets.isNotEmpty)
      SliverToBoxAdapter(child: NearBudgets(home.nearBudgets)),
    if (home.recent.isEmpty)
      EmptySliver(
        l.firstTxnTitle,
        body: l.firstTxnBody,
        // Only where the card above is short enough to leave room for it.
        icon: home.allowance == null ? 'list' : null,
      )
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
