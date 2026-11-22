import 'package:dio/dio.dart';

enum ApiErrorType { noConnection, timeout, unauthorized, server, unknown }

/// One clean error type for the whole app (UI never sees DioException).
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.code,
    this.type = ApiErrorType.unknown,
  });

  final String message;
  final int? statusCode;

  /// Machine readable server code, e.g. `account_not_verified`, `invalid_credentials`.
  final String? code;
  final ApiErrorType type;

  static const accountNotVerified = 'account_not_verified';

  bool get isNotVerified => code == accountNotVerified;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'اتصال به سرور زمان‌بر شد. دوباره تلاش کنید.',
          type: ApiErrorType.timeout,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'اتصال اینترنت برقرار نیست.',
          type: ApiErrorType.noConnection,
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final err = _extractError(e.response?.data);
        return ApiException(
          err.message ?? 'خطای سرور ($status)',
          statusCode: status,
          code: err.code,
          type: status == 401 ? ApiErrorType.unauthorized : ApiErrorType.server,
        );
      default:
        return const ApiException('خطای ناشناخته رخ داد.');
    }
  }

  /// Server error body (OpenAPI `ErrorResponse`):
  /// `{"error": {"code": "...", "message": "...", "details": {}}}`
  static ({String? code, String? message}) _extractError(dynamic data) {
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      return (
        code: err['code'] is String ? err['code'] as String : null,
        message: err['message'] is String ? err['message'] as String : null,
      );
    }
    return (code: null, message: null);
  }

  @override
  String toString() => message;
}
