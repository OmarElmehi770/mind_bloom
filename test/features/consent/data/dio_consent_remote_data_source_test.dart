import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/children/data/datasources/children_remote_data_source.dart';
import 'package:mommies_groub/features/children/data/models/child_model.dart';
import 'package:mommies_groub/features/consent/data/datasources/dio_consent_remote_data_source.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockChildrenRemoteDataSource extends Mock implements ChildrenRemoteDataSource {}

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
  late MockChildrenRemoteDataSource childrenRemote;
  late DioClient client;
  late DioConsentRemoteDataSource dataSource;

  final seededChildren = [
    ChildModel(
      id: 'child-1',
      parentId: 'parent-1',
      name: 'Liam Bennett',
      dateOfBirth: DateTime(2019, 4, 12),
      sex: 'male',
      avatarColorIndex: 0,
      createdAt: DateTime(2026, 1, 1),
    ),
    ChildModel(
      id: 'child-5',
      parentId: 'parent-1',
      name: 'Zain Bennett',
      dateOfBirth: DateTime(2022, 6, 10),
      sex: 'male',
      avatarColorIndex: 1,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    local = MockAuthLocalDataSource();
    childrenRemote = MockChildrenRemoteDataSource();
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_mother_1');
    when(() => local.clear()).thenAnswer((_) async {});
    when(() => childrenRemote.fetchChildren(any())).thenAnswer((_) async => seededChildren);

    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    client = DioClient(
      authInterceptor: AuthInterceptor(local),
      dio: dio,
    );
    dataSource = DioConsentRemoteDataSource(client, childrenRemote);
  });

  test('getConsents aggregates across mother children and synthesizes audit log', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      if (req.path == '/mother/children/child-1/consents') {
        return _jsonResponse({
          'success': true,
          'data': [
            {
              'id': 'consent-1',
              'childId': 'child-1',
              'specialistId': 'spec-1',
              'isActive': true,
              'revokedAt': null,
              'createdAt': '2026-11-20T10:00:00.000Z',
              'specialist': {
                'id': 'spec-1',
                'fullName': 'Dr. Ahmed Fathy',
                'specialty': 'Pediatric Psychology',
              },
            },
          ],
          'message': 'Request completed successfully',
        }, 200);
      }
      return _jsonResponse({
        'success': true,
        'data': [
          {
            'id': 'consent-2',
            'childId': 'child-5',
            'specialistId': 'spec-2',
            'isActive': false,
            'revokedAt': '2026-11-21T12:00:00.000Z',
            'createdAt': '2026-11-18T08:00:00.000Z',
            'specialist': {
              'id': 'spec-2',
              'fullName': 'Dr. Omar Haddad',
              'specialty': 'Speech Therapy',
            },
          },
        ],
        'message': 'Request completed successfully',
      }, 200);
    });

    final consents = (await dataSource.getConsents()).map((m) => m.toEntity()).toList();

    expect(consents.length, 2);
    expect(consents[0].id, 'consent-1');
    expect(consents[0].childName, 'Liam Bennett');
    expect(consents[0].specialistName, 'Dr. Ahmed Fathy');
    expect(consents[0].isGranted, isTrue);
    expect(consents[0].auditLog.length, 1);
    expect(consents[0].auditLog.first.action, 'GRANTED');

    expect(consents[1].id, 'consent-2');
    expect(consents[1].childName, 'Zain Bennett');
    expect(consents[1].isGranted, isFalse);
    expect(consents[1].auditLog.length, 2);
    expect(consents[1].auditLog.last.action, 'REVOKED');
  });

  test('grantConsent sends POST and handles 409 CONSENT_ALREADY_ACTIVE idempotently', () async {
    var postCount = 0;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      if (req.method == 'GET') {
        return _jsonResponse({
          'success': true,
          'data': [
            {
              'id': 'consent-1',
              'childId': 'child-1',
              'specialistId': 'spec-1',
              'isActive': true,
              'revokedAt': null,
              'createdAt': '2026-11-20T10:00:00.000Z',
              'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy', 'specialty': 'Psych'},
            },
          ],
          'message': 'Request completed successfully',
        }, 200);
      }

      postCount++;
      if (postCount == 1) {
        return _jsonResponse({
          'success': true,
          'data': {
            'id': 'consent-1',
            'childId': 'child-1',
            'specialistId': 'spec-1',
            'isActive': true,
            'revokedAt': null,
            'createdAt': '2026-11-22T10:00:00.000Z',
            'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy', 'specialty': 'Psych'},
          },
          'message': 'Request completed successfully',
        }, 201);
      }

      return _jsonResponse({
        'success': false,
        'message': 'Consent already active',
        'error': {'code': 'CONSENT_ALREADY_ACTIVE'},
      }, 409);
    });

    final created = (await dataSource.grantConsentForChild(
      childId: 'child-1',
      specialistId: 'spec-1',
      childName: 'Liam Bennett',
    ))
        .toEntity();
    expect(created.isGranted, isTrue);

    final idempotent = (await dataSource.grantConsentForChild(
      childId: 'child-1',
      specialistId: 'spec-1',
    ))
        .toEntity();
    expect(idempotent.id, 'consent-1');
    expect(idempotent.isGranted, isTrue);
  });

  test('revokeConsent calls DELETE /mother/children/:childId/consents/:id and locks record', () async {
    RequestOptions? capturedDelete;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      if (req.method == 'GET') {
        return _jsonResponse({
          'success': true,
          'data': req.path.contains('child-1')
              ? [
                  {
                    'id': 'consent-1',
                    'childId': 'child-1',
                    'specialistId': 'spec-1',
                    'isActive': true,
                    'revokedAt': null,
                    'createdAt': '2026-11-20T10:00:00.000Z',
                    'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy', 'specialty': 'Psych'},
                  },
                ]
              : [],
          'message': 'Request completed successfully',
        }, 200);
      }

      capturedDelete = req;
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'consent-1',
          'childId': 'child-1',
          'specialistId': 'spec-1',
          'isActive': false,
          'revokedAt': '2026-11-22T14:00:00.000Z',
          'createdAt': '2026-11-20T10:00:00.000Z',
          'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy', 'specialty': 'Psych'},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final revoked = (await dataSource.revokeConsent(
      consentId: 'consent-1',
      reason: 'FR-09 mid-call lock',
    ))
        .toEntity();

    expect(capturedDelete?.method, 'DELETE');
    expect(capturedDelete?.path, '/mother/children/child-1/consents/consent-1');
    expect(revoked.isGranted, isFalse);
    expect(revoked.auditLog.last.action, 'REVOKED');
    expect(revoked.auditLog.last.details, 'FR-09 mid-call lock');
  });

  test('updateConsentScope updates local scope override cleanly in Hybrid Mode', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': req.path.contains('child-1')
            ? [
                {
                  'id': 'consent-1',
                  'childId': 'child-1',
                  'specialistId': 'spec-1',
                  'isActive': true,
                  'revokedAt': null,
                  'createdAt': '2026-11-20T10:00:00.000Z',
                  'specialist': {'id': 'spec-1', 'fullName': 'Dr. Ahmed Fathy', 'specialty': 'Psych'},
                },
              ]
            : [],
        'message': 'Request completed successfully',
      }, 200);
    });

    final updated = (await dataSource.updateConsentScope(
      consentId: 'consent-1',
      scope: const ['milestones'],
    ))
        .toEntity();

    expect(updated.scope, ['milestones']);
    expect(updated.auditLog.last.action, 'SCOPE_UPDATED');
  });
}
