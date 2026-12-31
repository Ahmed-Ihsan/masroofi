import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';
import '../../ui/empty_sliver.dart';
import '../../ui/flow_summary.dart';
import '../../ui/load_error.dart';
import '../../ui/page_header.dart';
import '../../ui/txn_group_list.dart';
import '../../ui/wallet_card.dart';
import 'wallet_providers.dart';
import 'wallets_screen.dart';

/// One wallet: its balance, its month and its transactions.
class WalletDetailsScreen extends ConsumerWidget {
  const WalletDetailsScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final details = watchWalletDetails(ref, id);
    final name = details.value?.summary.wallet.name;
    return AppScreen(
      gap: 18,
      header: SubHeader(
        name ?? l.wallet,
        action: name == null
            ? null
            : CircleButton(
                'edit',
                l.editWallet,
                () => context.push<void>('/wallets/$id/edit'),
              ),
      ),
      slivers: switch (details) {
        AsyncData(value: null) => [EmptySliver(l.walletNotFound)],
        AsyncData(:final value?) => _content(context, ref, value, l),
        AsyncError() => [
          SliverToBoxAdapter(
            child: LoadError(() => retryWalletDetails(ref, id)),
          ),
        ],
        // For a moment only.
        _ => const [],
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    WalletDetails details,
    AppLocalizations l,
  ) {
    final WalletSummary(:wallet, :balance, :spent) = details.summary;
    return [
      SliverToBoxAdapter(
        child: WalletCard(
          name: l.currentBalance,
          color: wallet.color,
          balance: balance,
          caption: walletSpentLabel(context, ref, spent),
          minHeight: 158,
        ),
      ),
      SliverToBoxAdapter(
        child: FlowSummary(
          details.totals,
          inflowLabel: l.walletIn(ref.watch(periodWordProvider)),
          outflowLabel: l.walletOut(ref.watch(periodWordProvider)),
        ),
      ),
      if (details.canTransfer)
        SliverToBoxAdapter(
          child: AppButton(
            l.transferFromThis,
            () => context.push<void>('/txn/new?type=transfer&wallet=$id'),
            kind: AppButtonKind.secondary,
            icon: 'swap',
          ),
        ),
      if (details.groups.isEmpty)
        EmptySliver(l.walletNoTxns, icon: 'list')
      else
        TxnGroupList(groups: details.groups, dismissible: false, walletId: id),
    ];
  }
}
