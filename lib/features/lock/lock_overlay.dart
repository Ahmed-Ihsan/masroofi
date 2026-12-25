import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_logo.dart';
import '../../ui/app_screen.dart';
import '../../ui/fill_sliver.dart';
import '../../ui/toast.dart';
import 'lock_controller.dart';

/// Covers [child], which is every page of the app, while it is locked.
///
/// The pages stay as they are underneath, so nothing typed in them is lost, but
/// they are not drawn, read out or focused.
class LockOverlay extends ConsumerStatefulWidget {
  const LockOverlay({super.key, required this.navigator, required this.child});

  /// The one that shows toasts. This widget is above it.
  final GlobalKey<NavigatorState> navigator;
  final Widget child;

  @override
  ConsumerState<LockOverlay> createState() => _LockOverlayState();
}

class _LockOverlayState extends ConsumerState<LockOverlay> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _promptOnce);
    WidgetsBinding.instance.addPostFrameCallback((_) => _promptOnce());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The phone only shows its prompt over an app that is in front.
  void _promptOnce() {
    if (!mounted ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    if (ref.read(lockProvider.notifier).takePrompt()) _unlock();
  }

  Future<void> _unlock() async {
    final wasTurnedOff = await ref
        .read(lockProvider.notifier)
        .unlock(context.l10n);
    if (!wasTurnedOff || !mounted) return;
    final overlay = widget.navigator.currentState?.overlay;
    if (overlay == null) return;
    showToastIn(overlay, context.l10n.appLockStopped, icon: 'alert');
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = ref.watch(lockProvider);
    final theme = Theme.of(context);
    // The same widgets in both cases, or the pages would start over.
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: isLocked,
          child: ExcludeFocus(
            excluding: isLocked,
            child: ExcludeSemantics(
              excluding: isLocked,
              child: Theme(
                data: isLocked
                    ? theme.copyWith(pageTransitionsTheme: _withoutBackGesture)
                    : theme,
                child: widget.child,
              ),
            ),
          ),
        ),
        if (isLocked) LockPage(onUnlock: _unlock),
      ],
    );
  }
}

/// The default transition on Android closes its page with the back gesture by
/// itself, without asking [LockBackButtonDispatcher].
const _withoutBackGesture = PageTransitionsTheme(
  builders: {TargetPlatform.android: ZoomPageTransitionsBuilder()},
);

/// Keeps the back button from closing the pages under the lock. It does nothing
/// then: closing the app would lose what is typed in them.
class LockBackButtonDispatcher extends RootBackButtonDispatcher {
  LockBackButtonDispatcher(this._isLocked);

  final bool Function() _isLocked;

  @override
  Future<bool> didPopRoute() async => _isLocked() || await super.didPopRoute();
}

class LockPage extends StatelessWidget {
  const LockPage({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    return AppScreen(
      slivers: [
        FillSliver(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            spacing: 20,
            children: [
              Column(
                children: [
                  const AppLogo(size: 92),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      l.lockTitle,
                      textAlign: TextAlign.center,
                      style: appText(30, 44, FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.lockHint,
                    textAlign: TextAlign.center,
                    style: appText(16, 26, FontWeight.w400, tokens.ink2),
                  ),
                ],
              ),
              Container(
                width: 112,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.s1,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(
                  'finger',
                  size: 56,
                  color: tokens.accent,
                  strokeWidth: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
      bottom: AppButton(l.unlock, onUnlock),
    );
  }
}
