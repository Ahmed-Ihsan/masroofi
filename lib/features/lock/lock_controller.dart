import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/report_error.dart';
import 'device_auth.dart';
import 'secure_window.dart';

/// Whether the app is locked now.
final lockProvider = NotifierProvider<LockController, bool>(LockController.new);

/// Locks the app at its start, and after [_allowedAway] in the background.
class LockController extends Notifier<bool> {
  static const _allowedAway = Duration(minutes: 1);

  /// When the app went to the background. Null while it is in front.
  DateTime? _leftAt;

  bool _isAsking = false;
  bool _shouldPrompt = false;

  bool get _isLockOn => ref.read(currentSettingsProvider).lockEnabled;
  DateTime get _now => ref.read(nowProvider)();

  @override
  bool build() {
    final lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    ref.onDispose(lifecycle.dispose);
    // Follows what is saved, so that deleting all data is included.
    ref.listen(
      currentSettingsProvider.select((s) => s.lockEnabled),
      (_, isOn) => ref.read(secureWindowProvider).setSecure(isOn),
    );
    // Read, not watched: turning the lock on does not lock the app at once.
    return _shouldPrompt = _isLockOn;
  }

  void _onHide() => _leftAt = _now;

  /// Runs before the first frame of an app that comes back.
  void _onShow() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null || !_isLockOn) return;
    final away = _now.difference(leftAt);
    // Negative when the clock was moved back, perhaps to avoid the lock.
    if (away.isNegative || away >= _allowedAway) {
      state = true;
      _shouldPrompt = true;
    }
  }

  /// Whether to show the prompt without a tap. True once for each time the app
  /// is locked: the prompt itself makes the app resume, so asking on each
  /// resume would never end.
  bool takePrompt() {
    final should = state && _shouldPrompt;
    _shouldPrompt = false;
    return should;
  }

  /// Shows the prompt of the phone, unless it is shown already: its page for
  /// the PIN can cover the app for so long that coming back asks again.
  Future<AuthResult> authenticate(AppLocalizations l) async {
    if (_isAsking) return AuthResult.failed;
    _isAsking = true;
    try {
      return await ref.read(deviceAuthProvider).authenticate(l);
    } finally {
      _isAsking = false;
      // The answer can come before the app is back in front, or because the
      // user left it.
      if (ref.mounted && _isInBackground) _leftAt = _now;
    }
  }

  bool get _isInBackground => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => true,
    AppLifecycleState.inactive || AppLifecycleState.resumed || null => false,
  };

  /// Opens the app if the user is recognised.
  ///
  /// Also when the phone has no screen lock any more, as the user could never
  /// reach their data again. True if the lock was turned off because of that.
  Future<bool> unlock(AppLocalizations l) async {
    final result = await authenticate(l);
    if (!ref.mounted || result == AuthResult.failed) return false;
    state = false;
    if (result == AuthResult.success) return false;
    try {
      await ref
          .read(settingsRepositoryProvider)
          .update((s) => s.copyWith(lockEnabled: false));
      return true;
    } catch (error, stack) {
      reportError(error, stack, 'while turning the lock off');
      return false;
    }
  }
}
