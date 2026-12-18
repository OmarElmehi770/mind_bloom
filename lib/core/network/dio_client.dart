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

  /// Unwraps the `{ success, data, message }` envelope and throws a readable [Exception] on failure.
  static dynamic unwrapData(dynamic responseData) {
    if (responseData is! Map<String, dynamic>) {
      throw Exception('Unexpected response format from server.');
    }
    if (responseData['success'] == false) {
      final rawMessage = responseData['message'] as String?;
      final message = (rawMessage != null && rawMessage.trim().isNotEmpty)
          ? rawMessage.trim()
          : 'Request failed.';
      throw Exception(message);
    }
    return responseData['data'];
  }

  /// Extracts a user-friendly error message from a [DioException].
  static String errorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return 'Unable to connect to MindBloom. Please check your internet connection and try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled. Please try again.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final statusCode = e.response?.statusCode;
    final body = e.response?.data;
    if (body is Map) {
      final rawMessage = body['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        return rawMessage.trim();
      }
    }

    if (statusCode == 401 || statusCode == 403) {
      return 'Your session has expired. Please log in again.';
    }
    if (statusCode == 404) {
      return 'The requested record could not be found.';
    }
    if (statusCode == 400 || statusCode == 409 || statusCode == 422) {
      return 'Please check your input and try again.';
    }
    return "We couldn't reach MindBloom right now. Please try again.";
  }
}
