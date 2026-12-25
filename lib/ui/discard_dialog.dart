import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';

/// Asks whether to leave a form with changes. True only when the user agrees.
Future<bool> confirmDiscard(BuildContext context) async {
  final l = context.l10n;
  final tokens = context.tokens;
  TextButton button(BuildContext context, String label, Color color, bool ok) =>
      TextButton(
        onPressed: () => Navigator.pop(context, ok),
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: color,
          textStyle: appText(
            16,
            24,
            FontWeight.w600,
          ).copyWith(fontFamily: appFontFamily),
        ),
        child: Text(label),
      );

  final discard = await showDialog<bool>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(
        l.discardTitle,
        style: appText(20, 30, FontWeight.w600, tokens.ink),
      ),
      content: Text(
        l.discardBody,
        style: appText(15, 24, FontWeight.w400, tokens.ink2),
      ),
      actions: [
        button(context, l.keepEditing, tokens.accent, false),
        button(context, l.discard, tokens.danger, true),
      ],
    ),
  );
  return discard ?? false;
}
