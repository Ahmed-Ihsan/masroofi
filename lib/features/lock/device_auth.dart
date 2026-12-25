import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/report_error.dart';

enum AuthResult {
  success,
  failed,

  /// The phone has no screen lock, so nobody can be recognised.
  unavailable,
}

/// The fingerprint, face or PIN of the phone.
abstract interface class DeviceAuth {
  /// Whether the phone has a screen lock.
  Future<bool> isAvailable();

  /// Shows the prompt of the phone, in the language of [l].
  Future<AuthResult> authenticate(AppLocalizations l);
}

final deviceAuthProvider = Provider<DeviceAuth>(
  (_) => LocalDeviceAuth(LocalAuthentication()),
);

class LocalDeviceAuth implements DeviceAuth {
  LocalDeviceAuth(this._plugin);

  final LocalAuthentication _plugin;

  @override
  Future<bool> isAvailable() => _plugin.isDeviceSupported();

  /// [AuthResult.unavailable] opens the app without asking, so it is only for
  /// a phone that says it has no screen lock. Every error is a failure.
  @override
  Future<AuthResult> authenticate(AppLocalizations l) async {
    try {
      if (!await isAvailable()) return AuthResult.unavailable;
      return await _prompt(l);
    } catch (error, stack) {
      reportError(error, stack, 'while asking for the lock of the phone');
      return AuthResult.failed;
    }
  }

  Future<AuthResult> _prompt(AppLocalizations l) async {
    try {
      final isRecognised = await _plugin.authenticate(
        localizedReason: l.lockHint,
        authMessages: [
          AndroidAuthMessages(
            signInTitle: l.lockPromptTitle,
            // The line under the title, which is English if left out.
            signInHint: '',
            cancelButton: l.cancel,
          ),
        ],
      );
      return isRecognised ? AuthResult.success : AuthResult.failed;
    } on LocalAuthException catch (error) {
      if (error.code == LocalAuthExceptionCode.noCredentialsSet) {
        return AuthResult.unavailable;
      }
      // Cancelled or not recognised, or the screen lock was just removed.
      return await isAvailable() ? AuthResult.failed : AuthResult.unavailable;
    }
  }
}
