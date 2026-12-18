import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../models/milestone_model.dart';
import 'milestones_remote_data_source.dart';

/// Real REST implementation of [MilestonesRemoteDataSource] backed by [DioClient].
class DioMilestonesRemoteDataSource implements MilestonesRemoteDataSource {
  const DioMilestonesRemoteDataSource(this._client);

  final DioClient _client;

  @override
  Future<List<MilestoneModel>> fetchCatalog({
    String? domain,
    int? ageMonths,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        if (domain != null && domain.trim().isNotEmpty) 'domain': domain.trim(),
        'ageMonths': ?ageMonths,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };
      final response = await _client.dio.get<dynamic>(
        '/mother/milestones',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return data
          .map((e) => MilestoneModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<List<MilestoneModel>> fetchMilestonesForChild(String childId) async {
    try {
      final response = await _client.dio.get<dynamic>('/mother/children/$childId/milestones');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic> || data['milestones'] is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      final list = data['milestones'] as List<dynamic>;
      return list
          .map((e) => MilestoneModel.fromJson(e as Map<String, dynamic>, childId: childId))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<MilestoneModel> toggleMilestoneCompletion(
    String milestoneId,
    String childId,
    bool completed, {
    String? notes,
  }) async {
    try {
      final path = '/mother/children/$childId/milestones/$milestoneId';
      final response = completed
          ? await _client.dio.put<dynamic>(
              path,
              data: {
                'achieved': true,
                if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
              },
            )
          : await _client.dio.patch<dynamic>(
              path,
              data: const {'achieved': false},
            );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return MilestoneModel.fromJson(data, childId: childId);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }
}
