import '../error/exceptions.dart';
import '../error/failures.dart';

/// Lightweight Either-style result type: [Ok] or [Err].
sealed class Result<T> {
  const Result();

  /// Pattern-matching helper with failure first (functional style).
  R fold<R>(R Function(Failure failure) onFailure, R Function(T data) onSuccess) =>
      switch (this) {
        Ok<T>(:final data) => onSuccess(data),
        Err<T>(:final failure) => onFailure(failure),
      };

  /// Pattern-matching helper with success and failure callbacks.
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) =>
      switch (this) {
        Ok<T>(data: final d) => success(d),
        Err<T>(failure: final f) => failure(f),
      };

  bool get isOk => this is Ok<T>;
}

final class Ok<T> extends Result<T> {
  const Ok(this.data);
  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Runs [body] and maps data-layer exceptions to [Failure]s.
///
/// Used by every repository implementation so the mapping is consistent.
Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on AuthException catch (e) {
    return Err(AuthFailure(e.message));
  } on ValidationException catch (e) {
    return Err(ValidationFailure(e.message));
  } on NotFoundException catch (e) {
    return Err(e.message == null ? const NotFoundFailure() : NotFoundFailure(e.message!));
  } on CacheException {
    return const Err(CacheFailure());
  } on ServerException catch (e) {
    return Err(e.message == null ? const ServerFailure() : ServerFailure(e.message!));
  } catch (_) {
    return const Err(ServerFailure('Something unexpected happened. Please try again.'));
  }
}
