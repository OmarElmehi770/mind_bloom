import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Pre-configured HTTP client for the MindBloom AI FastAPI service.
///
/// Uses a dedicated [Dio] instance without main-backend [AuthInterceptor]
/// and extended 75s timeouts to stay above upstream LLM timeouts.
class AiDioClient {
  AiDioClient({
    String baseUrl = AppConfig.aiBaseUrl,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 75),
                sendTimeout: const Duration(seconds: 75),
                responseType: ResponseType.bytes,
                headers: const {
                  'Content-Type': 'application/json; charset=utf-8',
                  'Accept': 'application/json',
                },
              ),
            ) {
    if (dio != null) {
      _dio.options
        ..baseUrl = _dio.options.baseUrl.isEmpty ? baseUrl : _dio.options.baseUrl
        ..connectTimeout ??= const Duration(seconds: 15)
        ..receiveTimeout ??= const Duration(seconds: 75)
        ..sendTimeout ??= const Duration(seconds: 75);
      _dio.options.headers['Content-Type'] ??= 'application/json; charset=utf-8';
      _dio.options.headers['Accept'] ??= 'application/json';
    }
  }

  final Dio _dio;

  Dio get dio => _dio;
}
