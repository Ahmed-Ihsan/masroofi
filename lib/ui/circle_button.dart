import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// A round button with an icon. [label] is for screen readers.
class CircleButton extends StatelessWidget {
  const CircleButton(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.dot = false,
    this.color,
    this.background,
  });

  static const double _size = 48;

  final String icon;
  final String label;
  final VoidCallback? onTap;

  /// Marks that something is turned on behind the button.
  final bool dot;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final fill = background ?? tokens.s2;
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Pressable(
        onTap: onTap,
        label: label,
        borderRadius: BorderRadius.circular(_size / 2),
        child: Ink(
          width: _size,
          height: _size,
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppIcon(icon, color: color ?? tokens.ink),
              if (dot)
                PositionedDirectional(
                  top: 13,
                  end: 13,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: tokens.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: fill,
                        width: 2,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
