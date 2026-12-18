import '../result/result.dart';

/// Base contract for domain use cases.
abstract interface class UseCase<Out, Params> {
  Future<Result<Out>> call(Params params);
}

/// Marker for use cases that take no parameters.
final class NoParams {
  const NoParams();
}
