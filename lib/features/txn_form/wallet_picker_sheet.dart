import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_sheet.dart';
import '../../ui/money_text.dart';
import '../../ui/pressable.dart';

/// Chooses one of [wallets]. Returns null when the sheet is closed.
Future<Wallet?> showWalletPicker(
  BuildContext context, {
  required String title,
  required List<Wallet> wallets,
  required String? selectedId,
}) => showAppSheet<Wallet>(
  context,
  title: title,
  builder: (context) => Column(
    spacing: 8,
    children: [
      for (final wallet in wallets)
        WalletTile(
          wallet,
          selected: wallet.id == selectedId,
          color: context.tokens.s2,
          onTap: () => Navigator.pop(context, wallet),
        ),
    ],
  ),
);

/// A wallet with its balance: an option in the sheet, or with a [label] a side
/// of a transfer.
class WalletTile extends ConsumerWidget {
  const WalletTile(
    this.wallet, {
    super.key,
    required this.onTap,
    required this.color,
    this.label,
    this.selected,
  });

  final Wallet wallet;
  final VoidCallback onTap;
  final Color color;

  /// Above the name.
  final String? label;

  /// Null when this is not one of several options.
  final bool? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final balance = ref.watch(
      balancesProvider.select((all) => all.value?[wallet.id]),
    );
    final gradient = AppTokens.wallet(wallet.color);
    final radius = BorderRadius.circular(24);
    final isLarge = isLargeText(context);
    final amount = balance == null
        ? null
        : MoneyText(
            balance,
            style: appText(14, 21, FontWeight.w400, tokens.ink2),
          );

    return Pressable(
      onTap: onTap,
      selected: selected,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(color: color, borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 52,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [gradient.start, gradient.end],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (label case final label?)
                      Text(
                        label,
                        style: appText(13, 20, FontWeight.w400, tokens.ink2),
                      ),
                    Text(
                      wallet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appText(17, 26, FontWeight.w600, tokens.ink),
                    ),
                    if (isLarge) ?amount,
                  ],
                ),
              ),
              if (!isLarge && amount != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: amount,
                ),
              if (selected == null)
                AppIcon(
                  'chevdown',
                  size: 18,
                  color: tokens.ink2,
                  strokeWidth: 2,
                )
              else
                SizedBox(
                  width: 22,
                  child: selected!
                      ? AppIcon('check', color: tokens.accent, strokeWidth: 2.6)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
