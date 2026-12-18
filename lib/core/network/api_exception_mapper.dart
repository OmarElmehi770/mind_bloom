import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Maps backend API envelopes and [DioException]s into domain-safe data exceptions.
abstract final class ApiExceptionMapper {
  /// Extracts `data` from the standard `{ success, data, message, error }` envelope.
  ///
  /// Throws a mapped domain exception if `success == false` or the body shape is invalid.
  static dynamic unwrapEnvelope(dynamic responseData) {
    if (responseData is! Map<String, dynamic>) {
      throw const ServerException('Unexpected response format from server.');
    }

    if (responseData['success'] == false) {
      final errorObj = responseData['error'];
      final errorCode = errorObj is Map ? errorObj['code'] as String? : null;
      final message = responseData['message'] as String?;
      throw fromErrorCode(errorCode: errorCode, statusCode: null, message: message);
    }

    return responseData['data'];
  }

  /// Converts a [DioException] into the corresponding app data exception.
  static Exception fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return const ServerException(
          'Unable to connect to MindBloom. Please check your internet connection and try again.',
        );
      case DioExceptionType.cancel:
        return const ServerException('Request was cancelled. Please try again.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final statusCode = e.response?.statusCode;
    final body = e.response?.data;

    String? errorCode;
    String? message;
    if (body is Map) {
      final errorObj = body['error'];
      if (errorObj is Map) {
        errorCode = errorObj['code'] as String?;
      }
      final rawMessage = body['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage;
      }
    }

    return fromErrorCode(
      errorCode: errorCode,
      statusCode: statusCode,
      message: message,
    );
  }

  /// Maps documented backend `error.code` values and HTTP statuses to exceptions.
  static Exception fromErrorCode({
    String? errorCode,
    int? statusCode,
    String? message,
  }) {
    switch (errorCode) {
      case 'INVALID_CREDENTIALS':
        return const AuthException("That email and password don't match our records.");
      case 'UNAUTHORIZED':
      case 'INVALID_TOKEN':
        return const AuthException('Your session has expired. Please log in again.');
      case 'FORBIDDEN':
        return const AuthException('This account does not have Mother Portal access.');
      case 'EMAIL_IN_USE':
        return const AuthException('An account with this email already exists. Try logging in.');
      case 'CONSENT_REQUIRED':
      case 'NO_ELIGIBLE_APPOINTMENT':
        return AuthException(message ?? 'Permission is required to access this record.');
      case 'NOT_FOUND':
        return NotFoundException(message ?? 'The requested record could not be found.');
      case 'CHILD_HAS_DEPENDENCIES':
        return const ValidationException(
          'This child cannot be deleted while linked to appointments, consents, clinical notes, or assigned activities.',
        );
      case 'VALIDATION_ERROR':
      case 'INVALID_JSON':
      case 'DATE_RANGE_TOO_LARGE':
      case 'CONSENT_ALREADY_ACTIVE':
      case 'BOOKING_CONFLICT':
      case 'CHILD_BOOKING_CONFLICT':
      case 'SLOT_IN_PAST':
      case 'OUTSIDE_AVAILABILITY':
      case 'INVALID_BOOKING_STATE':
      case 'INVALID_ACTIVITY_STATE':
      case 'INVALID_PLAN_STATE':
      case 'INVALID_TREATMENT_PLAN_STATE':
      case 'INVOICE_ALREADY_PAID':
        return ValidationException(message ?? 'Please check your input and try again.');
    }

    if (statusCode == 401 || statusCode == 403) {
      return AuthException(message ?? 'Your session has expired. Please log in again.');
    }
    if (statusCode == 404) {
      return NotFoundException(message ?? 'The requested record could not be found.');
    }
    if (statusCode == 400 || statusCode == 409 || statusCode == 422) {
      return ValidationException(message ?? 'Please check your input and try again.');
    }

    return ServerException(message ?? "We couldn't reach MindBloom right now. Please try again.");
  }
}
