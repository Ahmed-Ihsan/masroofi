import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/providers.dart';
import '../core/context.dart';
import '../core/report_error.dart';
import '../domain/models.dart';
import 'toast.dart';

/// Deletes [txn], with a message that can bring it back exactly as it is
/// given here. Throws when it cannot be deleted. Does not close the page.
Future<void> deleteTxnWithUndo(
  BuildContext context,
  WidgetRef ref,
  Txn txn,
) async {
  // Taken now: the page may be closed before the undo.
  final repository = ref.read(txnRepositoryProvider);
  final l = context.l10n;
  final overlay = Overlay.of(context, rootOverlay: true);

  Future<void> undo() async {
    try {
      await repository.restore(txn);
    } catch (error, stack) {
      reportError(error, stack, 'while undoing a deletion');
      if (overlay.mounted) showToastIn(overlay, l.undoFailed, icon: 'alert');
    }
  }

  await repository.delete(txn.id);
  if (!overlay.mounted) return;
  showToastIn(
    overlay,
    l.txnDeleted,
    icon: 'trash',
    action: ToastAction(l.undo, undo),
  );
}
