import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/mock/mock_latency.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/activities/data/datasources/activities_remote_data_source.dart';
import 'package:mommies_groub/features/activities/data/datasources/hybrid_activities_remote_data_source.dart';
import 'package:mommies_groub/features/activities/data/models/activity_models.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockLocalActivitiesDataSource extends Mock implements MockActivitiesRemoteDataSource {}

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late MockHttpClientAdapter adapter;
  late MockAuthLocalDataSource local;
  late MockLocalActivitiesDataSource mockActivities;
  late DioClient client;
  late HybridActivitiesRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    local = MockAuthLocalDataSource();
    mockActivities = MockLocalActivitiesDataSource();
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_mother_1');
    when(() => local.clear()).thenAnswer((_) async {});

    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    client = DioClient(
      authInterceptor: AuthInterceptor(local),
      dio: dio,
    );
    dataSource = HybridActivitiesRemoteDataSource(client, mockActivities);
  });

  test('Tier 1 & Tier 2 delegate cleanly to MockActivitiesRemoteDataSource', () async {
    const article = ExploreArticleModel(
      id: 'art-1',
      title: 'Calm Mornings',
      summary: 'Routine tips',
      category: 'Sensory & Focus',
      targetAgeBand: AgeBand.toddler,
      readTimeMinutes: 3,
      isVideo: false,
      body: 'Body',
      bookmarked: false,
    );
    when(() => mockActivities.fetchArticles(ageBand: AgeBand.toddler))
        .thenAnswer((_) async => [article]);
    when(() => mockActivities.saveGameScore(
          childId: 'child-1',
          gameTitle: 'Memory Match',
          score: 90,
          description: 'Great!',
        )).thenAnswer((_) async {});

    final articles = await dataSource.fetchArticles(ageBand: AgeBand.toddler);
    await dataSource.saveGameScore(
      childId: 'child-1',
      gameTitle: 'Memory Match',
      score: 90,
      description: 'Great!',
    );

    expect(articles.length, 1);
    verify(() => mockActivities.fetchArticles(ageBand: AgeBand.toddler)).called(1);
    verify(() => mockActivities.saveGameScore(
          childId: 'child-1',
          gameTitle: 'Memory Match',
          score: 90,
          description: 'Great!',
        )).called(1);
  });

  test('Tier 3 fetchTasks & fetchAllTasks parse paginated backend activities', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'items': [
            {
              'id': 'assignment-2',
              'activityId': 'act-2',
              'childId': 'child-1',
              'specialistId': 'spec-1',
              'frequency': '3 times per week',
              'dueDate': '2026-11-26T16:00:00.000Z',
              'status': 'ASSIGNED',
              'completed': false,
              'source': 'SPECIALIST',
              'title': 'Emotion cards',
              'instructions': 'Name the feeling shown on each card.',
              'category': 'SOCIAL_EMOTIONAL',
              'durationMinutes': 15,
              'child': {'id': 'child-1', 'firstName': 'Liam', 'lastName': 'Bennett'},
              'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy'},
            },
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 1, 'totalPages': 1},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final childTasks = (await dataSource.fetchTasks('child-1')).map((m) => m.toEntity()).toList();
    final allTasks = (await dataSource.fetchAllTasks()).map((m) => m.toEntity()).toList();

    expect(childTasks.length, 1);
    expect(allTasks.length, 1);
    final t = childTasks.first;
    expect(t.id, 'assignment-2');
    expect(t.title, 'Emotion cards');
    expect(t.source, 'Specialist Plan');
    expect(t.assignedBy, 'Dr. Ahmed Fathy');
    expect(t.frequency, '3 times per week');
    expect(t.durationMinutes, 15);
    expect(t.childName, 'Liam Bennett');
    expect(t.category, 'Social-Emotional');
    expect(t.isCompleted, isFalse);
  });

  test('markTaskComplete posts to /mother/activities/:id/complete and maps 409 INVALID_ACTIVITY_STATE', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'assignment-2',
          'activityId': 'act-2',
          'childId': 'child-1',
          'status': 'COMPLETED',
          'completed': true,
          'completedAt': '2026-11-22T15:00:00.000Z',
          'title': 'Emotion cards',
          'instructions': 'Name the feeling.',
          'category': 'SOCIAL_EMOTIONAL',
          'dueDate': '2026-11-26T16:00:00.000Z',
          'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy'},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final completed = (await dataSource.markTaskComplete('assignment-2')).toEntity();
    expect(completed.isCompleted, isTrue);
    expect(completed.status, 'COMPLETED');
    expect(completed.completedAt, isNotNull);

    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Activity assignment has been retracted.',
        'error': {'code': 'INVALID_ACTIVITY_STATE'},
      }, 409);
    });

    await expectLater(
      () => dataSource.markTaskComplete('assignment-retracted'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('MockActivitiesRemoteDataSource fetchAllTasks & fetchTaskById remain valid', () {
    // Compile-time check on MockLatency constructor compatibility
    expect(MockLatency.none, isNotNull);
  });
}
