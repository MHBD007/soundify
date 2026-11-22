import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../storage/app_prefs.dart';

/// Fingerprint / face unlock (local_auth).
///
/// Design: tokens stay in secure storage. Biometric is an *app lock* on top of
/// an existing session: when the user enabled it, the app asks for the
/// fingerprint at start-up before opening the main screens.
class BiometricService {
  BiometricService(this._prefs);

  final AppPrefs _prefs;
  final LocalAuthentication _auth = LocalAuthentication();

  /// True when the phone has biometric hardware AND at least one enrolled
  /// fingerprint / face.
  Future<bool> isAvailable() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      if (!await _auth.canCheckBiometrics) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isEnabled() => _prefs.isBiometricEnabled();

  /// Shows the system prompt. Any error / cancel => false.
  Future<bool> authenticate([String reason = 'برای ورود به Soundify هویت خود را تأیید کنید']) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } catch (_) {
      return false;
    }
  }

  /// Turning it ON requires one successful scan first.
  Future<bool> enable() async {
    if (!await isAvailable()) return false;
    final ok = await authenticate('برای فعال‌سازی ورود بیومتریک هویت خود را تأیید کنید');
    if (!ok) return false;
    await _prefs.setBiometricEnabled(true);
    return true;
  }

  Future<void> disable() => _prefs.setBiometricEnabled(false);
}

final biometricServiceProvider =
    Provider<BiometricService>((ref) => BiometricService(ref.watch(appPrefsProvider)));
