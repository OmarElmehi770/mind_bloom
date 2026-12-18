import 'package:dio/dio.dart';

import '../../../../core/network/auth_interceptor.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';
import 'auth_remote_data_source.dart';

/// Real REST implementation of [AuthRemoteDataSource] backed by [DioClient].
class DioAuthRemoteDataSource implements AuthRemoteDataSource {
  const DioAuthRemoteDataSource(this._client);

  final DioClient _client;

  @override
  Future<AuthResponseModel> login(String email, String password) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/auth/mother/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
        options: Options(extra: {AuthInterceptor.requiresAuthKey: false}),
      );
      final data = DioClient.unwrapData(response.data);
      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server.');
      }
      return AuthResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }

  @override
  Future<AuthResponseModel> register(String fullName, String email, String password) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/auth/mother/register',
        data: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'password': password,
        },
        options: Options(extra: {AuthInterceptor.requiresAuthKey: false}),
      );
      final data = DioClient.unwrapData(response.data);
      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server.');
      }
      return AuthResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }

  @override
  Future<UserModel> me(String token) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/auth/mother/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = DioClient.unwrapData(response.data);
      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server.');
      }
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  Future<void> logout(String token) async {
    // Stateless JWT on backend; local token is cleared by AuthRepositoryImpl.
  }
}
