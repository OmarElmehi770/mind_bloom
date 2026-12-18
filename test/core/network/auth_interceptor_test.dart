import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class _FakeRequestHandler extends RequestInterceptorHandler {
  RequestOptions? passedOptions;

  @override
  void next(RequestOptions requestOptions) {
    passedOptions = requestOptions;
  }
}

class _FakeErrorHandler extends ErrorInterceptorHandler {
  DioException? passedError;

  @override
  void next(DioException err) {
    passedError = err;
  }
}

void main() {
  late MockAuthLocalDataSource local;
  late int unauthorizedCalls;
  late AuthInterceptor interceptor;

  setUp(() {
    local = MockAuthLocalDataSource();
    unauthorizedCalls = 0;
    interceptor = AuthInterceptor(local, onUnauthorized: () => unauthorizedCalls++);
  });

  test('attaches Bearer token when available and requiresAuth is not false', () async {
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_123');
    final options = RequestOptions(path: '/mother/children');
    final handler = _FakeRequestHandler();

    await interceptor.onRequest(options, handler);

    expect(handler.passedOptions?.headers['Authorization'], 'Bearer jwt_123');
  });

  test('omits Authorization when requiresAuth is false', () async {
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_123');
    final options = RequestOptions(
      path: '/auth/mother/login',
      extra: {AuthInterceptor.requiresAuthKey: false},
    );
    final handler = _FakeRequestHandler();

    await interceptor.onRequest(options, handler);

    expect(handler.passedOptions?.headers.containsKey('Authorization'), isFalse);
    verifyNever(() => local.readToken());
  });

  test('preserves explicit Authorization header already set on request', () async {
    final options = RequestOptions(
      path: '/auth/mother/me',
      headers: {'Authorization': 'Bearer explicit_token'},
    );
    final handler = _FakeRequestHandler();

    await interceptor.onRequest(options, handler);

    expect(handler.passedOptions?.headers['Authorization'], 'Bearer explicit_token');
    verifyNever(() => local.readToken());
  });

  test('clears local token and invokes onUnauthorized on 401 for protected endpoints', () async {
    when(() => local.clear()).thenAnswer((_) async {});
    final req = RequestOptions(path: '/mother/children');
    final err = DioException(
      requestOptions: req,
      response: Response(requestOptions: req, statusCode: 401),
      type: DioExceptionType.badResponse,
    );
    final handler = _FakeErrorHandler();

    await interceptor.onError(err, handler);

    verify(() => local.clear()).called(1);
    expect(unauthorizedCalls, 1);
    expect(handler.passedError, same(err));
  });

  test('does not clear local token on 401 when requiresAuth is false', () async {
    final req = RequestOptions(
      path: '/auth/mother/login',
      extra: {AuthInterceptor.requiresAuthKey: false},
    );
    final err = DioException(
      requestOptions: req,
      response: Response(requestOptions: req, statusCode: 401),
      type: DioExceptionType.badResponse,
    );
    final handler = _FakeErrorHandler();

    await interceptor.onError(err, handler);

    verifyNever(() => local.clear());
    expect(unauthorizedCalls, 0);
  });
}
