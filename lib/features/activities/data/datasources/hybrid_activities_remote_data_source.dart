import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/age_calculator.dart';
import '../models/activity_models.dart';
import 'activities_remote_data_source.dart';

/// Hybrid Mode implementation of [ActivitiesRemoteDataSource]:
/// - Tier 1 (Explore Articles) & Tier 2 (Mini-Games/Timeline) stay on Mock.
/// - Tier 3 (Specialist-Assigned Activities) wire directly to the REST backend via [DioClient].
class HybridActivitiesRemoteDataSource implements ActivitiesRemoteDataSource {
  const HybridActivitiesRemoteDataSource(this._client, this._mock);

  final DioClient _client;
  final MockActivitiesRemoteDataSource _mock;

  @override
  Future<List<ExploreArticleModel>> fetchArticles({AgeBand? ageBand}) =>
      _mock.fetchArticles(ageBand: ageBand);

  @override
  Future<ExploreArticleModel> toggleBookmark(String articleId) =>
      _mock.toggleBookmark(articleId);

  @override
  Future<void> saveGameScore({
    required String childId,
    required String gameTitle,
    required int score,
    required String description,
  }) =>
      _mock.saveGameScore(
        childId: childId,
        gameTitle: gameTitle,
        score: score,
        description: description,
      );

  @override
  Future<List<ActivityTaskModel>> fetchAllTasks() async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/mother/activities',
        queryParameters: const {'page': 1, 'limit': 50},
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic> || data['items'] is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return (data['items'] as List<dynamic>)
          .map((e) => ActivityTaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<List<ActivityTaskModel>> fetchTasks(String childId) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/mother/children/$childId/activities',
        queryParameters: const {'page': 1, 'limit': 50},
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic> || data['items'] is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return (data['items'] as List<dynamic>)
          .map((e) => ActivityTaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ActivityTaskModel> fetchTaskById(String taskId) async {
    try {
      final response = await _client.dio.get<dynamic>('/mother/activities/$taskId');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return ActivityTaskModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ActivityTaskModel> markTaskComplete(String taskId) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/activities/$taskId/complete',
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return ActivityTaskModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }
}
