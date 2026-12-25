import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

enum AppButtonKind {
  primary,
  secondary,
  danger,
  text,

  /// Like [text], for what is rarely needed.
  quiet,

  /// Like [text], for a deletion that is asked about first.
  dangerText,

  /// On the daily card, which is lime itself in the dark theme.
  hero,
}

/// A full-width button. Disabled when [onTap] is null.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label,
    this.onTap, {
    super.key,
    this.kind = AppButtonKind.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonKind kind;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isText = switch (kind) {
      AppButtonKind.text ||
      AppButtonKind.quiet ||
      AppButtonKind.dangerText => true,
      _ => false,
    };
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (background, color) = switch (kind) {
      AppButtonKind.text => (null, onTap == null ? tokens.ink2 : tokens.accent),
      AppButtonKind.quiet => (
        null,
        onTap == null ? tokens.ink2.withValues(alpha: 0.45) : tokens.ink2,
      ),
      AppButtonKind.dangerText => (
        null,
        onTap == null ? tokens.ink2.withValues(alpha: 0.45) : tokens.danger,
      ),
      _ when onTap == null => (tokens.s2, tokens.ink2),
      AppButtonKind.primary => (tokens.lime, tokens.onLime),
      AppButtonKind.secondary => (tokens.s2, tokens.ink),
      AppButtonKind.danger => (tokens.dangerButton, tokens.onDangerButton),
      AppButtonKind.hero when isDark => (tokens.onLime, tokens.lime),
      AppButtonKind.hero => (tokens.lime, tokens.onLime),
    };
    final radius = BorderRadius.circular(20);

    return Pressable(
      onTap: onTap,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(color: background, borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: switch (kind) {
              _ when isText => 32,
              AppButtonKind.hero => 36,
              _ => 40,
            },
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              if (icon case final icon?)
                AppIcon(icon, size: 20, color: color, strokeWidth: 2.1),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: isText
                      ? appText(16, 24, FontWeight.w500, color)
                      : appText(17, 26, FontWeight.w600, color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
