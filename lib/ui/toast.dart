import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// A button on a toast.
final class ToastAction {
  const ToastAction(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;
}

OverlayEntry? _shown;

/// Shows a short message above the bottom bar, in place of any other. It stays
/// when the page that shows it is closed.
void showToast(
  BuildContext context,
  String text, {
  String icon = 'check',
  ToastAction? action,
}) => showToastIn(
  Overlay.of(context, rootOverlay: true),
  text,
  icon: icon,
  action: action,
);

/// [showToast] for work that may outlive the page it started on. [overlay] is
/// the root one, taken before the work.
void showToastIn(
  OverlayState overlay,
  String text, {
  String icon = 'check',
  ToastAction? action,
}) {
  dismissToast();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      text: text,
      icon: icon,
      action: action,
      onClosed: () => _remove(entry),
    ),
  );
  _shown = entry;
  overlay.insert(entry);
}

/// Removes the toast at once, if there is one.
void dismissToast() {
  if (_shown case final entry?) _remove(entry);
}

void _remove(OverlayEntry entry) {
  if (!identical(_shown, entry)) return;
  _shown = null;
  entry
    ..remove()
    ..dispose();
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.text,
    required this.icon,
    required this.action,
    required this.onClosed,
  });

  final String text;
  final String icon;
  final ToastAction? action;
  final VoidCallback onClosed;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  Timer? _timer;
  bool _isClosing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    // A screen reader needs time to reach the action.
    final seconds = MediaQuery.accessibleNavigationOf(context)
        ? 30
        : widget.action == null
        ? 4
        : 6;
    _timer = Timer(Duration(seconds: seconds), _close);
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1;
    } else {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_isClosing) return;
    _isClosing = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      // Never completes when the toast is replaced meanwhile.
      await _animation.reverse();
    }
    widget.onClosed();
  }

  void _act() {
    if (_isClosing) return;
    unawaited(_close());
    widget.action!.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Positioned(
      left: 16,
      right: 16,
      bottom: 104 + media.viewPadding.bottom + media.viewInsets.bottom,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: FadeTransition(
            opacity: _animation,
            child: SlideTransition(
              position: _animation.drive(
                Tween(begin: const Offset(0, 0.3), end: Offset.zero),
              ),
              child: _card(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(22);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [tokens.shadow],
      ),
      child: Material(
        color: tokens.pill,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              spacing: 12,
              children: [
                AppIcon(widget.icon, color: tokens.onPill, strokeWidth: 2.1),
                Expanded(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(
                      widget.text,
                      style: appText(15, 23, FontWeight.w500, tokens.onPill),
                    ),
                  ),
                ),
                if (widget.action case final action?)
                  Pressable(
                    onTap: _act,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 56,
                        minHeight: 48,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          action.label,
                          style: appText(15, 23, FontWeight.w600, tokens.onPill)
                              .copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: tokens.onPill,
                              ),
                        ),
                      ),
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
