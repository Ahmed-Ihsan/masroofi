import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/report_error.dart';
import '../core/theme/app_theme.dart';
import 'pressable.dart';
import 'toast.dart';

/// Something archived in a sheet, with a button to bring it back.
class ArchivedRow extends StatelessWidget {
  const ArchivedRow({
    super.key,
    required this.name,
    required this.onRestore,
    required this.child,
  });

  /// Says what the button restores, for screen readers.
  final String name;
  final Future<void> Function() onRestore;

  /// What is archived.
  final Widget child;

  Future<void> _restore(BuildContext context) async {
    final failed = context.l10n.restoreFailed;
    final overlay = Overlay.of(context, rootOverlay: true);
    try {
      await onRestore();
    } catch (error, stack) {
      reportError(error, stack, 'while restoring from the archive');
      if (overlay.mounted) showToastIn(overlay, failed, icon: 'alert');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    final restore = Pressable(
      onTap: () => _restore(context),
      label: '${l.restoreItem}: $name',
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              l.restoreItem,
              style: appText(15, 24, FontWeight.w600, tokens.accent),
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.s2,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 6, 12),
        child: isLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [child, restore],
              )
            : Row(
                spacing: 8,
                children: [
                  Expanded(child: child),
                  restore,
                ],
              ),
      ),
    );
  }
}
