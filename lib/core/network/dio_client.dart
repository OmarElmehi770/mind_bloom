import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'auth_interceptor.dart';

/// Pre-configured HTTP client for the MindBloom Mother REST API.
class DioClient {
  DioClient({
    required AuthInterceptor authInterceptor,
    String baseUrl = AppConfig.apiBaseUrl,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                sendTimeout: const Duration(seconds: 15),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    if (dio != null) {
      _dio.options
        ..baseUrl = _dio.options.baseUrl.isEmpty ? baseUrl : _dio.options.baseUrl
        ..connectTimeout ??= const Duration(seconds: 15)
        ..receiveTimeout ??= const Duration(seconds: 20)
        ..sendTimeout ??= const Duration(seconds: 15);
    }
    _dio.interceptors.add(authInterceptor);
  }

  final Dio _dio;

  Dio get dio => _dio;
}
