import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/children/data/datasources/dio_milestones_remote_data_source.dart';
import 'package:mommies_groub/features/children/domain/entities/milestone.dart';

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
  late DioMilestonesRemoteDataSource dataSource;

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
    dataSource = DioMilestonesRemoteDataSource(client);
  });

  test('fetchCatalog maps uppercase domains and min/max age months to AgeBand', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': [
          {
            'id': 'ms-1',
            'title': 'First words',
            'description': 'Says at least three recognizable words.',
            'domain': 'LANGUAGE',
            'minAgeMonths': 10,
            'maxAgeMonths': 18,
          },
          {
            'id': 'ms-12',
            'title': 'Expresses emotions with words',
            'description': 'Names feelings.',
            'domain': 'EMOTIONAL',
            'minAgeMonths': 30,
            'maxAgeMonths': 60,
          },
        ],
        'message': 'Request completed successfully',
      }, 200);
    });

    final catalog = await dataSource.fetchCatalog(domain: 'LANGUAGE', ageMonths: 12);

    expect(captured?.path, '/mother/milestones');
    expect(captured?.queryParameters, {'domain': 'LANGUAGE', 'ageMonths': 12});
    expect(catalog.length, 2);

    final first = catalog[0].toEntity('child-1');
    expect(first.domain, MilestoneDomain.speech);
    expect(first.ageBand, AgeBand.toddler);
    expect(first.ageRangeLabel, '10–18 mos');

    final second = catalog[1].toEntity('child-1');
    expect(second.domain, MilestoneDomain.social);
    expect(second.ageBand, AgeBand.preschool);
  });

  test('fetchMilestonesForChild parses { childId, summary, milestones } payload', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'childId': 'child-1',
          'summary': {'total': 2, 'achieved': 1, 'pending': 1},
          'milestones': [
            {
              'childMilestoneId': 'child-ms-1',
              'milestoneId': 'ms-1',
              'title': 'First words',
              'description': 'Says three words.',
              'domain': 'LANGUAGE',
              'minAgeMonths': 10,
              'maxAgeMonths': 18,
              'achieved': true,
              'achievedAt': '2026-05-05T06:00:00.000Z',
              'notes': 'Said ten words by 18 months.',
            },
            {
              'childMilestoneId': null,
              'milestoneId': 'ms-10',
              'title': 'Uses spoon independently',
              'description': 'Feeds self with spoon.',
              'domain': 'SELF_CARE',
              'minAgeMonths': 18,
              'maxAgeMonths': 36,
              'achieved': false,
              'achievedAt': null,
              'notes': null,
            },
          ],
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final list = await dataSource.fetchMilestonesForChild('child-1');

    expect(list.length, 2);
    final achieved = list[0].toEntity('child-1');
    expect(achieved.id, 'ms-1');
    expect(achieved.childMilestoneId, 'child-ms-1');
    expect(achieved.isCompleted, isTrue);
    expect(achieved.completedAt, DateTime.parse('2026-05-05T06:00:00.000Z'));
    expect(achieved.notes, 'Said ten words by 18 months.');

    final pending = list[1].toEntity('child-1');
    expect(pending.domain, MilestoneDomain.physical);
    expect(pending.isCompleted, isFalse);
    expect(pending.childMilestoneId, isNull);
  });

  test('toggleMilestoneCompletion uses PUT when achieved=true and PATCH when false', () async {
    final capturedRequests = <RequestOptions>[];
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      capturedRequests.add(req);
      final isPut = req.method == 'PUT';
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'child-ms-9',
          'childId': 'child-1',
          'milestoneId': 'ms-6',
          'achieved': isPut,
          'achievedAt': isPut ? '2026-11-22T12:00:00.000Z' : null,
          'notes': isPut ? 'Named 4 colors!' : null,
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final markRes = await dataSource.toggleMilestoneCompletion(
      'ms-6',
      'child-1',
      true,
      notes: 'Named 4 colors!',
    );
    expect(capturedRequests[0].method, 'PUT');
    expect(capturedRequests[0].path, '/mother/children/child-1/milestones/ms-6');
    expect(capturedRequests[0].data, {'achieved': true, 'notes': 'Named 4 colors!'});
    expect(markRes.toEntity('child-1').isCompleted, isTrue);
    expect(markRes.toEntity('child-1').notes, 'Named 4 colors!');

    final unmarkRes = await dataSource.toggleMilestoneCompletion('ms-6', 'child-1', false);
    expect(capturedRequests[1].method, 'PATCH');
    expect(capturedRequests[1].data, {'achieved': false});
    expect(unmarkRes.toEntity('child-1').isCompleted, isFalse);
  });

  test('maps 404 NOT_FOUND to NotFoundException', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Milestone not found',
        'error': {'code': 'NOT_FOUND'},
      }, 404);
    });

    await expectLater(
      () => dataSource.fetchMilestonesForChild('unknown-child'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
