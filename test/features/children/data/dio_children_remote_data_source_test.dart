import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/children/data/datasources/dio_children_remote_data_source.dart';
import 'package:mommies_groub/features/children/data/models/child_model.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';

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
  late DioChildrenRemoteDataSource dataSource;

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
    dataSource = DioChildrenRemoteDataSource(client);
  });

  test('fetchChildren parses live backend schema (fullName, birthDate, gender, photoUrl)', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': [
          {
            'id': 'child-1',
            'firstName': 'Liam',
            'lastName': 'Bennett',
            'fullName': 'Liam Bennett',
            'birthDate': '2019-04-12T00:00:00.000Z',
            'gender': 'MALE',
            'photoUrl': 'https://i.pravatar.cc/150?img=5',
            'parentId': 'parent-1',
            'createdAt': '2026-11-21T20:56:13.178Z',
          },
          {
            'id': 'child-5',
            'firstName': 'Zain',
            'lastName': 'Bennett',
            'dateOfBirth': '2022-06-10T00:00:00.000Z',
            'gender': 'OTHER',
            'photoUrl': null,
            'parentId': 'parent-1',
            'createdAt': '2026-11-21T20:56:13.178Z',
          },
        ],
        'message': 'Request completed successfully',
      }, 200);
    });

    final children = await dataSource.fetchChildren('parent-1');

    expect(captured?.headers['Authorization'], 'Bearer jwt_mother_1');
    expect(children.length, 2);

    final first = children[0].toEntity();
    expect(first.name, 'Liam Bennett');
    expect(first.sex, BiologicalSex.male);
    expect(first.photoUrl, 'https://i.pravatar.cc/150?img=5');

    final second = children[1].toEntity();
    expect(second.name, 'Zain Bennett');
    expect(second.sex, BiologicalSex.other);
  });

  test('createChild sends fullName, birthDate, and uppercase gender', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'child-99',
          'fullName': 'Laila Hassan',
          'birthDate': '2023-05-01T00:00:00.000Z',
          'gender': 'FEMALE',
          'parentId': 'parent-1',
          'createdAt': '2026-11-22T12:00:00.000Z',
        },
        'message': 'Request completed successfully',
      }, 201);
    });

    final model = ChildModel(
      id: 'temp',
      parentId: 'parent-1',
      name: 'Laila Hassan',
      dateOfBirth: DateTime(2023, 5, 1),
      sex: 'female',
      avatarColorIndex: 0,
      createdAt: DateTime(2026, 11, 22),
    );

    final created = await dataSource.createChild(model);

    expect(captured?.method, 'POST');
    expect(captured?.data, {
      'fullName': 'Laila Hassan',
      'birthDate': '2023-05-01',
      'gender': 'FEMALE',
    });
    expect(created.id, 'child-99');
    expect(created.toEntity().sex, BiologicalSex.female);
  });

  test('updateChild sends PATCH and returns updated ChildModel', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'child-1',
          'fullName': 'Liam Updated',
          'birthDate': '2019-04-12T00:00:00.000Z',
          'gender': 'MALE',
          'parentId': 'parent-1',
          'createdAt': '2026-11-21T20:56:13.178Z',
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final updated = await dataSource.updateChild(
      ChildModel(
        id: 'child-1',
        parentId: 'parent-1',
        name: 'Liam Updated',
        dateOfBirth: DateTime(2019, 4, 12),
        sex: 'male',
        avatarColorIndex: 0,
        createdAt: DateTime(2026, 11, 21),
      ),
    );

    expect(captured?.method, 'PATCH');
    expect(captured?.path, '/mother/children/child-1');
    expect(updated.name, 'Liam Updated');
  });

  test('deleteChild maps 409 CHILD_HAS_DEPENDENCIES to ValidationException', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Child has existing records',
        'error': {'code': 'CHILD_HAS_DEPENDENCIES'},
      }, 409);
    });

    await expectLater(
      () => dataSource.deleteChild('child-1'),
      throwsA(isA<ValidationException>()),
    );
  });
}
