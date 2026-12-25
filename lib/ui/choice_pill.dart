import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// One option among many, as in the filter sheet.
class ChoicePill extends StatelessWidget {
  const ChoicePill(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
    this.icon,
    this.exclusive = true,
  });

  final String label;

  /// Null when it opens something and is not an option itself.
  final bool? selected;
  final VoidCallback? onTap;
  final String? icon;

  /// False when several can be selected together.
  final bool exclusive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isSelected = selected ?? false;
    final color = isSelected ? tokens.onLime : tokens.ink;
    final radius = BorderRadius.circular(22);
    return Pressable(
      onTap: onTap,
      selected: selected,
      exclusive: exclusive,
      borderRadius: radius,
      // 48 pixels to tap around a shape of 44.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected ? tokens.lime : tokens.s2,
            borderRadius: radius,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (icon case final icon?)
                  AppIcon(icon, size: 18, color: color, strokeWidth: 2),
                Flexible(
                  child: Text(
                    label,
                    style: appText(15, 23, FontWeight.w500, color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
