import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Pre-configured Dio client for authenticated FastAPI requests.
///
/// Mock repositories do not use this client.
Dio createApiClient({
  Future<String?> Function()? tokenProvider,
  void Function(int statusCode)? onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenProvider?.call();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          onUnauthorized?.call(401);
        }
        handler.next(error);
      },
    ),
  );

  return dio;
}
