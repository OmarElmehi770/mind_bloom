import 'package:equatable/equatable.dart';

/// Domain-level failure surfaced to the presentation layer.
///
/// Messages are user-friendly and never contain stack traces or
/// implementation details (NFR-15).
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Network / server is unreachable or returned an unexpected error.
final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'We couldn\'t reach MindBloom right now. Please try again.',
  ]);
}

/// Wrong credentials, expired session, etc.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Input rejected by business rules.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Requested record does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'We couldn\'t find what you were looking for.']);
}

/// Local storage problem.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Something went wrong saving on this device.']);
}
