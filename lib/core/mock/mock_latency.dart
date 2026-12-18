import 'dart:math';

import '../error/exceptions.dart';

/// Simulates network latency (and optionally random failures) for mock data
/// sources so loading / error states are exercised (NFR-02, NFR-17).
class MockLatency {
  MockLatency({
    this.minMs = 300,
    this.maxMs = 900,
    this.failureRate = 0,
    Random? random,
  }) : _random = random ?? Random();

  /// Instant, never-failing instance for unit tests.
  factory MockLatency.none() => MockLatency(minMs: 0, maxMs: 0);

  final int minMs;
  final int maxMs;

  /// Probability in [0, 1] that a call throws [ServerException].
  double failureRate;
  final Random _random;

  Future<void> call() async {
    final span = maxMs - minMs;
    final ms = minMs + (span > 0 ? _random.nextInt(span) : 0);
    if (ms > 0) await Future<void>.delayed(Duration(milliseconds: ms));
    if (failureRate > 0 && _random.nextDouble() < failureRate) {
      throw const ServerException('Simulated network failure');
    }
  }
}
