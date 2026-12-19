abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mommeis-group-back-end-i2dh.vercel.app/api/v1',
  );

  static const String aiBaseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'https://mommeis-group-ai.onrender.com/',
  );
}
