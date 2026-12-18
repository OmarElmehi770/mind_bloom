import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../models/child_model.dart';
import 'children_remote_data_source.dart';

/// Real REST implementation of [ChildrenRemoteDataSource] backed by [DioClient].
class DioChildrenRemoteDataSource implements ChildrenRemoteDataSource {
  const DioChildrenRemoteDataSource(this._client);

  final DioClient _client;

  @override
  Future<List<ChildModel>> fetchChildren(String parentId) async {
    try {
      final response = await _client.dio.get<dynamic>('/mother/children');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return data
          .map((e) => ChildModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ChildModel> createChild(ChildModel child) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/children',
        data: child.toApiCreateJson(),
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return ChildModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ChildModel> updateChild(ChildModel child) async {
    try {
      final response = await _client.dio.patch<dynamic>(
        '/mother/children/${child.id}',
        data: child.toApiUpdateJson(),
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return ChildModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<void> deleteChild(String childId) async {
    try {
      final response = await _client.dio.delete<dynamic>('/mother/children/$childId');
      ApiExceptionMapper.unwrapEnvelope(response.data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }
}
