import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../models/observation_model.dart';
import 'observations_remote_data_source.dart';

/// Real REST implementation of [ObservationsRemoteDataSource] backed by [DioClient].
class DioObservationsRemoteDataSource implements ObservationsRemoteDataSource {
  const DioObservationsRemoteDataSource(this._client);

  final DioClient _client;

  @override
  Future<List<ObservationModel>> fetchObservations(
    String childId, {
    String? category,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/mother/children/$childId/observations',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (category != null && category.trim().isNotEmpty)
            'category': ObservationModel.categoryToApi(category),
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic> || data['items'] is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      final items = data['items'] as List<dynamic>;
      return items
          .map((e) => ObservationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ObservationModel> fetchObservationById(String observationId) async {
    try {
      final response = await _client.dio.get<dynamic>('/mother/observations/$observationId');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return ObservationModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ObservationModel> createObservation(ObservationModel model) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/children/${model.childId}/observations',
        data: model.toApiCreateJson(),
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return ObservationModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ObservationModel> updateObservation(ObservationModel model) async {
    // Hybrid Mode: backend does not expose an observation update endpoint yet.
    throw const ValidationException(
      'Editing saved observations is not supported by the server yet.',
    );
  }

  @override
  Future<void> deleteObservation(String observationId) async {
    // Hybrid Mode: backend does not expose an observation delete endpoint yet.
    throw const ValidationException(
      'Deleting saved observations is not supported by the server yet.',
    );
  }
}
