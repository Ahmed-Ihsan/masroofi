import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/report_error.dart';

/// Hides the app from the list of recent apps, and prevents screenshots.
abstract interface class SecureWindow {
  Future<void> setSecure(bool on);
}

final secureWindowProvider = Provider<SecureWindow>(
  (_) => const ChannelSecureWindow(),
);

/// Asks `MainActivity`, which owns the window.
class ChannelSecureWindow implements SecureWindow {
  const ChannelSecureWindow();

  static const channel = MethodChannel('com.msrofy.app/window');

  /// Never fails: the app is still usable when its window cannot be hidden.
  @override
  Future<void> setSecure(bool on) async {
    try {
      await channel.invokeMethod<void>('setSecure', on);
    } catch (error, stack) {
      reportError(error, stack, 'while hiding the window');
    }
  }
}
