import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/pressable.dart';
import 'wallet_picker_sheet.dart';

/// The two sides of a transfer, with a button between them that swaps them.
class TransferWallets extends StatelessWidget {
  const TransferWallets({
    super.key,
    required this.from,
    required this.to,
    required this.onFrom,
    required this.onTo,
    required this.onSwap,
  });

  final Wallet from;
  final Wallet to;
  final VoidCallback onFrom;
  final VoidCallback onTo;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = context.tokens.s1;
    // Both have the same height, so the middle is between them.
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          spacing: 8,
          children: [
            WalletTile(from, label: l.fromWallet, color: color, onTap: onFrom),
            WalletTile(to, label: l.toWallet, color: color, onTap: onTo),
          ],
        ),
        _swapButton(context),
      ],
    );
  }

  Widget _swapButton(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(24);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [BoxShadow(color: tokens.bg, spreadRadius: 5)],
      ),
      child: Pressable(
        onTap: onSwap,
        label: context.l10n.swapWallets,
        borderRadius: radius,
        child: Ink(
          width: 52,
          height: 48,
          decoration: BoxDecoration(color: tokens.lime, borderRadius: radius),
          child: Center(
            child: AppIcon('updown', color: tokens.onLime, strokeWidth: 2.2),
          ),
        ),
      ),
    );
  }
}

/// In place of [TransferWallets] while there is only one wallet.
class SecondWalletNeeded extends StatelessWidget {
  const SecondWalletNeeded({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Column(
      spacing: 16,
      children: [
        Text(
          context.l10n.needSecondWallet,
          textAlign: TextAlign.center,
          style: appText(15, 24, FontWeight.w400, context.tokens.ink2),
        ),
        AppButton(
          context.l10n.addSecondWallet,
          onAdd,
          kind: AppButtonKind.secondary,
          icon: 'plus',
        ),
      ],
    ),
  );
}
