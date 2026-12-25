import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';

/// Asks before something that loses or hides data. True only when the user
/// agrees, with the button named [confirm].
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String cancel,
  required String confirm,
}) async {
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

  final isConfirmed = await showDialog<bool>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(title, style: appText(20, 30, FontWeight.w600, tokens.ink)),
      content: Text(body, style: appText(15, 24, FontWeight.w400, tokens.ink2)),
      actions: [
        button(context, cancel, tokens.accent, false),
        button(context, confirm, tokens.danger, true),
      ],
    ),
  );
  return isConfirmed ?? false;
}
