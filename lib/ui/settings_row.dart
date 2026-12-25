import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// A row of a [SurfaceCard]: an icon, a label, and what is chosen or opened.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    this.icon,
    this.hint,
    this.value,
    this.trailing,
    this.color,
    this.isLast = false,
    this.onTap,
  });

  final String label;
  final String? icon;

  /// A smaller line under the label.
  final String? hint;
  final String? value;

  /// Shown at the end in place of the arrow.
  final Widget? trailing;

  /// The colour of the icon and label, for a dangerous action.
  final Color? color;

  /// The last row has no line under it.
  final bool isLast;

  /// Without it, the row only shows information and has no arrow.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final row = LayoutBuilder(
      builder: (context, constraints) => Row(
        spacing: 14,
        children: [
          if (icon case final icon?) AppIcon(icon, color: color ?? tokens.ink2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: appText(16, 25, FontWeight.w500, color ?? tokens.ink),
                ),
                if (hint case final hint?)
                  Text(
                    hint,
                    style: appText(13, 20, FontWeight.w400, tokens.ink2),
                  ),
              ],
            ),
          ),
          if (value case final value?)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.4),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: appText(14, 22, FontWeight.w400, tokens.ink2),
              ),
            ),
          if (trailing case final trailing?)
            trailing
          else if (onTap != null)
            AppIcon('fwd', size: 18, color: tokens.ink2, strokeWidth: 2),
        ],
      ),
    );
    final content = Ink(
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: tokens.line)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: hint == null ? 46 : 56),
        child: Align(heightFactor: 1, child: row),
      ),
    );
    return onTap == null
        ? MergeSemantics(
            child: Material(type: MaterialType.transparency, child: content),
          )
        : Pressable(onTap: onTap, child: content);
  }
}
