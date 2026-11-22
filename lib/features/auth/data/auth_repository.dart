import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../../shared/models/app_user.dart';

/// Answer of "send me a code" endpoints (OTP and password reset).
class CodeInfo {
  const CodeInfo({this.resendAfter = 60, this.expiresIn = 300});

  /// Seconds before the user may ask for a new code (drives the countdown).
  final int resendAfter;
  final int expiresIn;

  factory CodeInfo.fromJson(dynamic json) {
    final m = json is Map ? json : const {};
    return CodeInfo(
      resendAfter: (m['resend_after'] as num?)?.toInt() ?? 60,
      expiresIn: (m['expires_in'] as num?)?.toInt() ?? 300,
    );
  }
}

/// All auth endpoints. Paths and body keys are verified against the
/// server's OpenAPI schema (see `docs/openapi.json`).
///
/// Account flow on this server: register -> OTP verify (account becomes
/// verified, NO tokens are returned) -> login (tokens).
class AuthRepository {
  AuthRepository(this._dio, this._tokens);

  final Dio _dio;
  final TokenStorage _tokens;

  Future<void> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) =>
      guardApi(() => _dio.post(ApiConstants.register, data: {
            'email': email,
            'username': username,
            'password': password,
            if (displayName != null && displayName.isNotEmpty) 'display_name': displayName,
          }));

  /// Saves the tokens (secure storage) and returns the user.
  Future<AppUser> login({required String email, required String password}) =>
      guardApi(() async {
        final res = await _dio.post(ApiConstants.login, data: {'email': email, 'password': password});
        final data = res.data as Map<String, dynamic>;
        final t = AuthTokens.fromJson(data);
        await _tokens.saveTokens(access: t.access, refresh: t.refresh);
        return AppUser.fromJson(data['user'] as Map<String, dynamic>? ?? const {});
      });

  Future<CodeInfo> requestOtp(String email) => guardApi(() async {
        final res = await _dio.post(ApiConstants.otpRequest, data: {'email': email});
        return CodeInfo.fromJson(res.data);
      });

  /// Verifies the e-mail. The user must log in afterwards.
  Future<void> verifyOtp({required String email, required String code}) => guardApi(() async {
        final res = await _dio.post(ApiConstants.otpVerify, data: {'email': email, 'code': code});
        final verified = res.data is Map && (res.data as Map)['verified'] == true;
        if (!verified) throw const ApiException('کد تأیید نادرست است.');
      });

  Future<CodeInfo> requestReset(String email) => guardApi(() async {
        final res = await _dio.post(ApiConstants.resetRequest, data: {'email': email});
        return CodeInfo.fromJson(res.data);
      });

  Future<void> confirmReset({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      guardApi(() => _dio.post(ApiConstants.resetConfirm,
          data: {'email': email, 'code': code, 'new_password': newPassword}));

  Future<AppUser> me() => guardApi(() async {
        final res = await _dio.get(ApiConstants.me);
        return AppUser.fromJson(res.data as Map<String, dynamic>);
      });

  /// Best effort: tell the server to blacklist the refresh token, then
  /// always clear local tokens (even offline).
  Future<void> logout() async {
    try {
      final refresh = await _tokens.readRefreshToken();
      if (refresh != null) {
        await _dio.post(ApiConstants.logout, data: {'refresh': refresh});
      }
    } catch (_) {
      // ignore: local logout must succeed regardless
    }
    await _tokens.clear();
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider), ref.watch(tokenStorageProvider)),
);

final meProvider = FutureProvider.autoDispose<AppUser>(
  (ref) => ref.watch(authRepositoryProvider).me(),
);
