import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/money.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';
import '../../ui/load_error.dart';
import '../../ui/money_text.dart';
import '../../ui/page_header.dart';
import '../../ui/toast.dart';
import '../../ui/wallet_card.dart';
import 'archived_wallets_sheet.dart';
import 'wallet_providers.dart';

/// All active wallets and their total. Holding a card moves it.
class WalletsScreen extends ConsumerStatefulWidget {
  const WalletsScreen({super.key});

  @override
  ConsumerState<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends ConsumerState<WalletsScreen> {
  /// The ids of all wallets as they were just dropped, until that is saved and
  /// read again. Without it the card would jump back for a moment.
  List<String>? _dropped;

  List<WalletSummary> _inOrder(List<WalletSummary> active) {
    final dropped = _dropped;
    if (dropped == null) return active;
    return [...active]..sort(
      (a, b) =>
          dropped.indexOf(a.wallet.id).compareTo(dropped.indexOf(b.wallet.id)),
    );
  }

  Future<void> _move(List<WalletSummary> shown, int from, int to) async {
    final active = [for (final summary in shown) summary.wallet.id];
    active.insert(to, active.removeAt(from));
    // Archived wallets keep their places between the others.
    final moved = active.iterator;
    final order = [
      for (final Wallet(:id, :archived) in ref.read(walletsProvider).value!)
        if (archived) id else (moved..moveNext()).current,
    ];
    setState(() => _dropped = order);
    try {
      await ref.read(walletRepositoryProvider).reorder(order);
    } catch (error, stack) {
      reportError(error, stack, 'while ordering the wallets');
      if (!mounted) return;
      setState(() => _dropped = null);
      showToast(context, context.l10n.saveFailed, icon: 'alert');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.listen(walletsProvider, (_, _) => setState(() => _dropped = null));
    return AppScreen(
      gap: 18,
      header: PageHeader(
        l.tabWallets,
        l.walletsSubtitle,
        action: CircleButton(
          'plus',
          l.addWallet,
          () => context.push<void>('/wallets/new'),
        ),
      ),
      slivers: switch (watchWallets(ref)) {
        AsyncData(:final value) => _content(value, l),
        AsyncError() => [
          SliverToBoxAdapter(child: LoadError(() => retryWallets(ref))),
        ],
        // For a moment only.
        _ => const [],
      },
    );
  }

  List<Widget> _content(WalletsData data, AppLocalizations l) {
    final active = _inOrder(data.active);
    return [
      SliverPadding(
        padding: const EdgeInsets.only(bottom: 7),
        sliver: SliverToBoxAdapter(child: _Total(data.total)),
      ),
      SliverReorderableList(
        itemCount: active.length,
        onReorderItem: (from, to) => _move(active, from, to),
        proxyDecorator: _lifted,
        itemBuilder: (_, index) => ReorderableDelayedDragStartListener(
          key: ValueKey(active[index].wallet.id),
          index: index,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: index == active.length - 1 ? 0 : 12,
            ),
            child: _WalletItem(active[index]),
          ),
        ),
      ),
      if (active.length > 1)
        SliverToBoxAdapter(
          child: AppButton(
            l.transferBetween,
            () => context.push<void>('/txn/new?type=transfer'),
            kind: AppButtonKind.secondary,
            icon: 'swap',
          ),
        ),
      if (data.archived.isNotEmpty)
        SliverToBoxAdapter(
          child: AppButton(
            l.archivedItems,
            () => showArchivedWallets(context),
            kind: AppButtonKind.quiet,
            icon: 'archive',
          ),
        ),
    ];
  }

  /// A card grows a little while it is held.
  Widget _lifted(Widget child, int _, Animation<double> animation) =>
      MediaQuery.disableAnimationsOf(context)
      ? child
      : ScaleTransition(
          scale: animation.drive(Tween(begin: 1, end: 1.03)),
          child: child,
        );
}

class _Total extends StatelessWidget {
  const _Total(this.total);

  final int total;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.totalBalance,
          style: appText(14, 22, FontWeight.w400, context.tokens.ink2),
        ),
        MoneyText(
          total,
          showCurrency: true,
          currencySize: 17,
          style: appText(38, 50, FontWeight.w600),
        ),
      ],
    ),
  );
}

class _WalletItem extends ConsumerWidget {
  const _WalletItem(this.summary);

  final WalletSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WalletSummary(:wallet, :balance, :spent) = summary;
    return WalletCard(
      name: wallet.name,
      color: wallet.color,
      balance: balance,
      caption: walletSpentLabel(context, ref, spent),
      onTap: () => context.push<void>('/wallets/${wallet.id}'),
      // The list makes each item one stop, with the actions that move it.
      isOwnNode: false,
    );
  }
}

/// The line under a balance: what was spent from the wallet this period.
String walletSpentLabel(BuildContext context, WidgetRef ref, int spent) {
  final l = context.l10n;
  final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
  final period = ref.watch(periodWordProvider);
  return spent == 0
      ? l.walletNotSpent(period)
      : l.walletSpent(period, ltrIsolate(formatMinor(spent, decimals)));
}
