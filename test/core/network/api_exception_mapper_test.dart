import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/api_exception_mapper.dart';

void main() {
  group('ApiExceptionMapper.unwrapEnvelope', () {
    test('returns data when success is true', () {
      final data = ApiExceptionMapper.unwrapEnvelope({
        'success': true,
        'data': {'id': 'parent-1'},
        'message': 'Request completed successfully',
      });

      expect(data, {'id': 'parent-1'});
    });

    test('throws ServerException when response is not a Map', () {
      expect(
        () => ApiExceptionMapper.unwrapEnvelope('invalid-body'),
        throwsA(isA<ServerException>()),
      );
    });

    test('throws mapped exception when success is false', () {
      expect(
        () => ApiExceptionMapper.unwrapEnvelope({
          'success': false,
          'message': 'Invalid credentials',
          'error': {'code': 'INVALID_CREDENTIALS'},
        }),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('ApiExceptionMapper.fromErrorCode & fromDioException', () {
    test('maps documented auth error codes to AuthException', () {
      for (final code in [
        'INVALID_CREDENTIALS',
        'UNAUTHORIZED',
        'INVALID_TOKEN',
        'FORBIDDEN',
        'EMAIL_IN_USE',
        'CONSENT_REQUIRED',
        'NO_ELIGIBLE_APPOINTMENT',
      ]) {
        expect(
          ApiExceptionMapper.fromErrorCode(errorCode: code, message: 'err'),
          isA<AuthException>(),
          reason: 'Expected AuthException for $code',
        );
      }
    });

    test('maps NOT_FOUND to NotFoundException', () {
      expect(
        ApiExceptionMapper.fromErrorCode(errorCode: 'NOT_FOUND', message: 'Missing'),
        isA<NotFoundException>(),
      );
    });

    test('maps CHILD_HAS_DEPENDENCIES & booking conflict codes to ValidationException', () {
      for (final code in [
        'CHILD_HAS_DEPENDENCIES',
        'VALIDATION_ERROR',
        'INVALID_JSON',
        'DATE_RANGE_TOO_LARGE',
        'CONSENT_ALREADY_ACTIVE',
        'BOOKING_CONFLICT',
        'CHILD_BOOKING_CONFLICT',
        'SLOT_IN_PAST',
        'OUTSIDE_AVAILABILITY',
        'INVALID_BOOKING_STATE',
        'INVALID_ACTIVITY_STATE',
      ]) {
        expect(
          ApiExceptionMapper.fromErrorCode(errorCode: code, message: 'Invalid'),
          isA<ValidationException>(),
          reason: 'Expected ValidationException for $code',
        );
      }
    });

    test('maps connection timeout DioException to ServerException', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/auth/mother/login'),
        type: DioExceptionType.connectionTimeout,
      );

      expect(ApiExceptionMapper.fromDioException(err), isA<ServerException>());
    });

    test('falls back to HTTP status codes when error.code is missing', () {
      expect(
        ApiExceptionMapper.fromDioException(
          DioException(
            requestOptions: RequestOptions(path: '/mother/children'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/mother/children'),
              statusCode: 401,
              data: {'message': 'Token expired'},
            ),
          ),
        ),
        isA<AuthException>(),
      );

      expect(
        ApiExceptionMapper.fromDioException(
          DioException(
            requestOptions: RequestOptions(path: '/mother/children/c1'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/mother/children/c1'),
              statusCode: 404,
            ),
          ),
        ),
        isA<NotFoundException>(),
      );

      expect(
        ApiExceptionMapper.fromDioException(
          DioException(
            requestOptions: RequestOptions(path: '/mother/children/c1'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/mother/children/c1'),
              statusCode: 409,
              data: {'message': 'Conflict'},
            ),
          ),
        ),
        isA<ValidationException>(),
      );
    });
  });
}
