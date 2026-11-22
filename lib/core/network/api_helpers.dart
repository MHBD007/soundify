import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Runs a Dio call and converts DioException -> ApiException.
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}
