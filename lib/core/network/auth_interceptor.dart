import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';

/// Attaches the mother's JWT Bearer token to authenticated API requests
/// and clears local session state if a protected request returns 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._local, {this.onUnauthorized});

  static const String requiresAuthKey = 'requiresAuth';

  final AuthLocalDataSource _local;
  final VoidCallback? onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final requiresAuth = options.extra[requiresAuthKey] != false;
    final hasExplicitAuthHeader = options.headers.keys.any(
      (k) => k.toLowerCase() == 'authorization',
    );

    if (requiresAuth && !hasExplicitAuthHeader) {
      final token = await _local.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final requiresAuth = err.requestOptions.extra[requiresAuthKey] != false;
    if (err.response?.statusCode == 401 && requiresAuth) {
      await _local.clear();
      onUnauthorized?.call();
    }

    handler.next(err);
  }
}
