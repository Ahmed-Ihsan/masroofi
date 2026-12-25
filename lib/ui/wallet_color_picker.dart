import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/l10n/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import '../domain/models.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// The colours a wallet can have, one of which is selected.
class WalletColorPicker extends StatelessWidget {
  const WalletColorPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final WalletColor selected;
  final ValueChanged<WalletColor> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      ExcludeSemantics(
        child: Text(
          context.l10n.color,
          style: appText(14, 22, FontWeight.w400, context.tokens.ink2),
        ),
      ),
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: context.l10n.walletColorGroup,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 2,
          runSpacing: 14,
          children: [
            for (final color in WalletColor.values) _swatch(context, color),
          ],
        ),
      ),
    ],
  );

  Widget _swatch(BuildContext context, WalletColor color) {
    final tokens = context.tokens;
    final gradient = AppTokens.wallet(color);
    final isSelected = color == selected;
    final radius = BorderRadius.circular(18);
    return DecoratedBox(
      // A ring with a gap inside it. An Ink would cut it off.
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isSelected
            ? [
                BoxShadow(color: tokens.accent, spreadRadius: 5),
                BoxShadow(color: tokens.bg, spreadRadius: 3),
              ]
            : null,
      ),
      child: Pressable(
        onTap: () => onChanged(color),
        selected: isSelected,
        label: _name(color, context.l10n),
        borderRadius: radius,
        child: Ink(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [gradient.start, gradient.end],
            ),
          ),
          child: isSelected
              ? Center(
                  child: AppIcon(
                    'check',
                    color: gradient.ink,
                    strokeWidth: 2.6,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  static String _name(WalletColor color, AppLocalizations l) => switch (color) {
    WalletColor.lime => l.walletColorLime,
    WalletColor.sky => l.walletColorSky,
    WalletColor.coal => l.walletColorCoal,
    WalletColor.coral => l.walletColorCoral,
    WalletColor.violet => l.walletColorViolet,
    WalletColor.sand => l.walletColorSand,
  };
}
