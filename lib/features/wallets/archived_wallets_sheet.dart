import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_sheet.dart';
import '../../ui/money_text.dart';
import '../../ui/pressable.dart';
import '../../ui/toast.dart';

/// Lists the archived wallets, to bring them back.
Future<void> showArchivedWallets(BuildContext context) => showAppSheet<void>(
  context,
  title: context.l10n.archivedWallets,
  builder: (_) => const _ArchivedWallets(),
);

class _ArchivedWallets extends ConsumerWidget {
  const _ArchivedWallets();

  static List<Wallet> _archivedIn(AsyncValue<List<Wallet>> wallets) => [
    for (final wallet in wallets.value ?? const <Wallet>[])
      if (wallet.archived) wallet,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Closes with the last one.
    ref.listen(walletsProvider, (before, now) {
      final hadSome = before != null && _archivedIn(before).isNotEmpty;
      if (hadSome && now.hasValue && _archivedIn(now).isEmpty) {
        Navigator.pop(context);
      }
    });
    return Column(
      spacing: 8,
      children: [
        for (final wallet in _archivedIn(ref.watch(walletsProvider)))
          _ArchivedWallet(wallet, key: ValueKey(wallet.id)),
      ],
    );
  }
}

class _ArchivedWallet extends ConsumerWidget {
  const _ArchivedWallet(this.wallet, {super.key});

  final Wallet wallet;

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final failed = context.l10n.restoreFailed;
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await ref.read(walletRepositoryProvider).setArchived(wallet.id, false);
    } catch (error, stack) {
      reportError(error, stack, 'while restoring a wallet');
      if (overlay.mounted) showToastIn(overlay, failed, icon: 'alert');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final balance = ref.watch(
      balancesProvider.select((all) => all.value?[wallet.id]),
    );
    final radius = BorderRadius.circular(16);
    final about = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            wallet.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appText(17, 26, FontWeight.w600, tokens.ink),
          ),
          MoneyText(
            balance ?? wallet.openingBalance,
            showCurrency: true,
            currencySize: 13,
            style: appText(14, 21, FontWeight.w400, tokens.ink2),
          ),
        ],
      ),
    );
    final restore = Pressable(
      onTap: () => _restore(context, ref),
      label: '${l.restoreWallet}: ${wallet.name}',
      borderRadius: radius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              l.restoreWallet,
              style: appText(15, 24, FontWeight.w600, tokens.accent),
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.s2,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 6, 12),
        child: isLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [about, restore],
              )
            : Row(
                spacing: 8,
                children: [
                  Expanded(child: about),
                  restore,
                ],
              ),
      ),
    );
  }
}
