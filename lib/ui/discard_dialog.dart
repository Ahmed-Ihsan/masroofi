import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import 'confirm_dialog.dart';

/// Asks whether to leave a form with changes. True only when the user agrees.
Future<bool> confirmDiscard(BuildContext context) {
  final l = context.l10n;
  return confirmAction(
    context,
    title: l.discardTitle,
    body: l.discardBody,
    cancel: l.keepEditing,
    confirm: l.discard,
  );
}
