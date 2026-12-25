import 'dart:async';

import 'package:msrofy/core/l10n/app_localizations.dart';
import 'package:msrofy/features/lock/device_auth.dart';
import 'package:msrofy/features/lock/secure_window.dart';

/// The phone's own lock, without its prompt.
class FakeDeviceAuth implements DeviceAuth {
  FakeDeviceAuth({this.isSecure = true, this.answer = AuthResult.success});

  /// Whether the phone has a screen lock.
  bool isSecure;

  /// What the prompt ends with. When null it stays open until [finish].
  AuthResult? answer;

  /// How many times the prompt was shown.
  int prompts = 0;

  Completer<AuthResult>? _open;

  void finish(AuthResult result) => _open!.complete(result);

  @override
  Future<bool> isAvailable() async => isSecure;

  @override
  Future<AuthResult> authenticate(AppLocalizations l) async {
    if (!isSecure) return AuthResult.unavailable;
    prompts++;
    if (answer case final answer?) return answer;
    return (_open = Completer()).future;
  }
}

/// Remembers what the window was told.
class FakeSecureWindow implements SecureWindow {
  final calls = <bool>[];

  @override
  Future<void> setSecure(bool on) async => calls.add(on);
}
