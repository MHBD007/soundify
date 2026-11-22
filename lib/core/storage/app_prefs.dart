import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive flags only (NO tokens here).
class AppPrefs {
  static const _kOnboardingSeen = 'onboarding_seen';
  static const _kBiometricEnabled = 'biometric_enabled';

  Future<bool> isOnboardingSeen() async =>
      (await SharedPreferences.getInstance()).getBool(_kOnboardingSeen) ?? false;

  Future<void> setOnboardingSeen() async =>
      (await SharedPreferences.getInstance()).setBool(_kOnboardingSeen, true);

  Future<bool> isBiometricEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_kBiometricEnabled) ?? false;

  Future<void> setBiometricEnabled(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_kBiometricEnabled, value);
}

final appPrefsProvider = Provider<AppPrefs>((ref) => AppPrefs());
