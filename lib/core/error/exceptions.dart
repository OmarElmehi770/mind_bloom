/// Exceptions thrown by data sources; converted to [Failure]s in repositories.
class ServerException implements Exception {
  const ServerException([this.message]);
  final String? message;

  @override
  String toString() => 'ServerException($message)';
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => 'AuthException($message)';
}

class NotFoundException implements Exception {
  const NotFoundException([this.message]);
  final String? message;

  @override
  String toString() => 'NotFoundException($message)';
}

class CacheException implements Exception {
  const CacheException([this.message]);
  final String? message;

  @override
  String toString() => 'CacheException($message)';
}

class ValidationException implements Exception {
  const ValidationException(this.message);
  final String message;

  @override
  String toString() => 'ValidationException($message)';
}
