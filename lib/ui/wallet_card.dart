import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/ellipse_gradient.dart';
import '../core/theme/tokens.dart';
import '../domain/models.dart';
import 'app_icon.dart';
import 'money_text.dart';
import 'pressable.dart';

/// A wallet with its balance, on its gradient.
class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.name,
    required this.color,
    required this.balance,
    required this.caption,
    this.minHeight = 164,
    this.onTap,
    this.isOwnNode = true,
  });

  final String name;
  final WalletColor color;
  final int balance;

  /// The line under the balance.
  final String caption;
  final double minHeight;
  final VoidCallback? onTap;

  /// See [Pressable.isOwnNode].
  final bool isOwnNode;

  static const _padding = EdgeInsets.symmetric(horizontal: 22, vertical: 18);

  @override
  Widget build(BuildContext context) {
    final gradient = AppTokens.wallet(color);
    final radius = BorderRadius.circular(28);
    final content = Ink(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: ellipseGradient(
          start: gradient.start,
          end: gradient.end,
          center: Alignment.topLeft,
          radiusX: 0.9,
          radiusY: 1.3,
        ),
      ),
      padding: _padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight - _padding.vertical),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(16, 26, FontWeight.w500, gradient.ink),
                  ),
                ),
                AppIcon('wallet', color: gradient.ink, strokeWidth: 2),
              ],
            ),
            MoneyText(
              balance,
              showCurrency: true,
              style: appText(34, 44, FontWeight.w600, gradient.ink),
            ),
            Text(
              caption,
              style: appText(14, 22, FontWeight.w400, gradient.ink),
            ),
          ],
        ),
      ),
    );
    return onTap == null
        ? MergeSemantics(
            child: Material(type: MaterialType.transparency, child: content),
          )
        : Pressable(
            onTap: onTap,
            borderRadius: radius,
            isOwnNode: isOwnNode,
            child: content,
          );
  }
}
