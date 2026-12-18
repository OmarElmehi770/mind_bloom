/// Application-level environment configuration.
///
/// Can be overridden at build/run time using `--dart-define`:
/// - `API_BASE_URL`: Override backend base URL (e.g., local server).
/// - `AI_BASE_URL`: Override MindBloom AI FastAPI base URL.
/// - `USE_REAL_BACKEND`: Toggle between Hybrid live-API mode and pure Mock mode.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mommeis-group-back-end-i2dh.vercel.app/api/v1',
  );

  static const String aiBaseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'https://mommeis-group-ai.onrender.com/',
  );

  /// Hybrid Mode flag: when true, migrated modules (Phase 1+: Auth, Children)
  /// use real Dio remote data sources while unmigrated modules stay on Mock.
  static const bool useRealBackend = bool.fromEnvironment(
    'USE_REAL_BACKEND',
    defaultValue: true,
  );
}
