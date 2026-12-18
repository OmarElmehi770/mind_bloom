import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/auth/data/datasources/dio_auth_remote_data_source.dart';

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
  late DioAuthRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    local = MockAuthLocalDataSource();
    when(() => local.readToken()).thenAnswer((_) async => null);
    when(() => local.clear()).thenAnswer((_) async {});

    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    client = DioClient(
      authInterceptor: AuthInterceptor(local),
      dio: dio,
    );
    dataSource = DioAuthRemoteDataSource(client);
  });

  test('login parses { token, mother } envelope from backend', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'token': 'jwt.mother.token',
          'mother': {
            'id': 'parent-1',
            'fullName': 'Nora Bennett',
            'email': 'nora.bennett@example.test',
            'phone': '555-0201',
            'createdAt': '2026-11-21T20:56:12.383Z',
          },
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final res = await dataSource.login('  nora.bennett@example.test ', 'Password123!');

    expect(captured?.path, '/auth/mother/login');
    expect(captured?.data, {'email': 'nora.bennett@example.test', 'password': 'Password123!'});
    expect(captured?.headers.containsKey('Authorization'), isFalse);
    expect(res.token, 'jwt.mother.token');
    expect(res.user.id, 'parent-1');
    expect(res.user.fullName, 'Nora Bennett');
  });

  test('register posts fullName/email/password and parses mother payload', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'token': 'jwt.reg.token',
          'mother': {
            'id': 'parent-9',
            'fullName': 'Sara Hassan',
            'email': 'sara@example.test',
            'phone': null,
            'createdAt': '2026-11-22T10:00:00.000Z',
          },
        },
        'message': 'Request completed successfully',
      }, 201);
    });

    final res = await dataSource.register('Sara Hassan', 'sara@example.test', 'Pass1234!');

    expect(res.token, 'jwt.reg.token');
    expect(res.user.fullName, 'Sara Hassan');
  });

  test('me sends explicit Bearer token and parses mother profile', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'parent-1',
          'fullName': 'Nora Bennett',
          'email': 'nora.bennett@example.test',
          'phone': '555-0201',
          'createdAt': '2026-11-21T20:56:12.383Z',
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final user = await dataSource.me('explicit_jwt');

    expect(captured?.headers['Authorization'], 'Bearer explicit_jwt');
    expect(user.id, 'parent-1');
    expect(user.email, 'nora.bennett@example.test');
  });

  test('login throws AuthException on 401 INVALID_CREDENTIALS', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Invalid email or password',
        'error': {'code': 'INVALID_CREDENTIALS'},
      }, 401);
    });

    await expectLater(
      () => dataSource.login('nora.bennett@example.test', 'wrong'),
      throwsA(isA<AuthException>()),
    );
  });

  test('register throws AuthException on 409 EMAIL_IN_USE', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Email already registered',
        'error': {'code': 'EMAIL_IN_USE'},
      }, 409);
    });

    await expectLater(
      () => dataSource.register('Nora', 'nora.bennett@example.test', 'Password123!'),
      throwsA(isA<AuthException>()),
    );
  });
}
