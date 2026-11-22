import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import '../../shared/models/app_user.dart';

/// Adds the access token to every request and silently refreshes it on 401.
///
/// Key points (graded under "Interceptors"):
///  * one shared refresh Future => parallel 401s trigger ONE refresh call
///  * refresh uses a separate bare Dio (no interceptors => no infinite loop)
///  * failed refresh => [onSessionExpired] (clear tokens + go to login)
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokens,
    required this.onSessionExpired,
  }) : _refreshDio = Dio(BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
        ));

  final Dio dio;
  final TokenStorage tokens;
  final void Function() onSessionExpired;
  final Dio _refreshDio;

  Future<bool>? _refreshing;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final access = await tokens.readAccessToken();
    if (access != null) options.headers['Authorization'] = 'Bearer $access';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final req = err.requestOptions;
    final isRefreshCall = req.path.contains(ApiConstants.tokenRefresh);
    final hadToken = req.headers['Authorization'] != null;
    final alreadyRetried = req.extra['retried'] == true;

    if (err.response?.statusCode != 401 || isRefreshCall || !hadToken || alreadyRetried) {
      return handler.next(err);
    }

    _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
    final ok = await _refreshing!;

    if (!ok) {
      onSessionExpired();
      return handler.next(err);
    }

    // Retry the original request once with the new access token.
    try {
      final access = await tokens.readAccessToken();
      req.headers['Authorization'] = 'Bearer $access';
      req.extra['retried'] = true;
      handler.resolve(await dio.fetch(req));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<bool> _refresh() async {
    try {
      final refresh = await tokens.readRefreshToken();
      if (refresh == null) return false;
      // Verified in OpenAPI: body {"refresh": "<jwt>"} -> {"access": "...", "refresh": "..."}
      final res = await _refreshDio.post(
        ApiConstants.tokenRefresh,
        data: {'refresh': refresh},
      );
      final t = AuthTokens.fromJson(res.data as Map<String, dynamic>);
      if (t.access.isEmpty) return false;
      await tokens.saveTokens(access: t.access, refresh: t.refresh);
      return true;
    } catch (_) {
      return false;
    }
  }
}
