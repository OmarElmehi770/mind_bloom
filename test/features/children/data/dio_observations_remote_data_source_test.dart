import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/children/data/datasources/dio_observations_remote_data_source.dart';
import 'package:mommies_groub/features/children/data/models/observation_model.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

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
  late DioClient client;
  late DioObservationsRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    local = MockAuthLocalDataSource();
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_mother_1');
    when(() => local.clear()).thenAnswer((_) async {});

    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    client = DioClient(
      authInterceptor: AuthInterceptor(local),
      dio: dio,
    );
    dataSource = DioObservationsRemoteDataSource(client);
  });

  test('fetchObservations parses paginated { items } and normalizes categories', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'childId': 'child-1',
          'items': [
            {
              'id': 'observation-6',
              'childId': 'child-1',
              'category': 'BEHAVIOR',
              'content': 'Used visual timer independently.',
              'observedAt': '2026-11-20T16:00:00.000Z',
              'createdAt': '2026-11-21T20:56:15.856Z',
            },
            {
              'id': 'observation-2',
              'childId': 'child-1',
              'category': 'SLEEP',
              'content': 'Bedtime routine is calmer.',
              'observedAt': '2026-11-19T18:00:00.000Z',
              'createdAt': '2026-11-21T20:56:15.856Z',
            },
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 2, 'totalPages': 1},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final list = await dataSource.fetchObservations('child-1');

    expect(captured?.path, '/mother/children/child-1/observations');
    expect(list.length, 2);
    expect(list[0].category, 'Behavioral');
    expect(list[0].note, 'Used visual timer independently.');
    expect(list[0].createdAt, DateTime.parse('2026-11-20T16:00:00.000Z'));
    expect(list[1].category, 'Sleep');
  });

  test('fetchObservationById fetches /mother/observations/:id', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'obs-9',
          'childId': 'child-1',
          'category': 'LANGUAGE',
          'content': 'Said three clear sentences.',
          'observedAt': '2026-11-22T09:00:00.000Z',
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final obs = await dataSource.fetchObservationById('obs-9');
    expect(obs.id, 'obs-9');
    expect(obs.category, 'Language');
    expect(obs.note, 'Said three clear sentences.');
  });

  test('createObservation posts uppercase category, content, and observedAt', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'obs-new',
          'childId': 'child-1',
          'category': 'BEHAVIOR',
          'content': 'Calm transition after playtime.',
          'observedAt': '2026-11-22T11:00:00.000Z',
        },
        'message': 'Request completed successfully',
      }, 201);
    });

    final created = await dataSource.createObservation(
      ObservationModel(
        id: 'temp',
        childId: 'child-1',
        category: 'Behavioral',
        note: '  Calm transition after playtime. ',
        createdAt: DateTime.utc(2026, 11, 22, 11),
      ),
    );

    expect(captured?.method, 'POST');
    expect(captured?.path, '/mother/children/child-1/observations');
    expect(captured?.data, {
      'category': 'BEHAVIOR',
      'content': 'Calm transition after playtime.',
      'observedAt': '2026-11-22T11:00:00.000Z',
    });
    expect(created.id, 'obs-new');
    expect(created.category, 'Behavioral');
  });

  test('updateObservation and deleteObservation fail gracefully with ValidationException', () async {
    final model = ObservationModel(
      id: 'obs-1',
      childId: 'child-1',
      category: 'Sensory',
      note: 'Updated note',
      createdAt: DateTime.utc(2026, 11, 22),
    );

    await expectLater(
      () => dataSource.updateObservation(model),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      () => dataSource.deleteObservation('obs-1'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('maps 404 NOT_FOUND to NotFoundException', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Observation not found',
        'error': {'code': 'NOT_FOUND'},
      }, 404);
    });

    await expectLater(
      () => dataSource.fetchObservationById('missing'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
