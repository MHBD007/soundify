import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

/// The single network client of the app (base URL, timeouts, interceptors).
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: ApiConstants.connectTimeout,
    receiveTimeout: ApiConstants.receiveTimeout,
    headers: {'Accept': 'application/json'},
  ));

  dio.interceptors.add(AuthInterceptor(
    dio: dio,
    tokens: ref.read(tokenStorageProvider),
    // read lazily to avoid a provider cycle (auth controller -> repo -> dio)
    onSessionExpired: () => ref.read(authControllerProvider.notifier).forceLogout(),
  ));

  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(requestBody: false, responseBody: false));
  }
  return dio;
});
