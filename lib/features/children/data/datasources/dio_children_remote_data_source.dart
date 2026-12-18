import 'package:dio/dio.dart';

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
      final data = DioClient.unwrapData(response.data);
      if (data is! List<dynamic>) {
        throw Exception('Unexpected response format from server.');
      }
      return data
          .map((e) => ChildModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }

  @override
  Future<ChildModel> createChild(ChildModel child) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/children',
        data: child.toApiCreateJson(),
      );
      final data = DioClient.unwrapData(response.data);
      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server.');
      }
      return ChildModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }

  @override
  Future<ChildModel> updateChild(ChildModel child) async {
    try {
      final response = await _client.dio.patch<dynamic>(
        '/mother/children/${child.id}',
        data: child.toApiUpdateJson(),
      );
      final data = DioClient.unwrapData(response.data);
      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server.');
      }
      return ChildModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }

  @override
  Future<void> deleteChild(String childId) async {
    try {
      final response = await _client.dio.delete<dynamic>('/mother/children/$childId');
      DioClient.unwrapData(response.data);
    } on DioException catch (e) {
      throw Exception(DioClient.errorMessage(e));
    }
  }
}
