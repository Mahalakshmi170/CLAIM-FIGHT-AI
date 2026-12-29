/// Runtime configuration flags for CLAIM FIGHT AI.
///
/// SECURITY: Never place a Gemini API key or any backend secret in Flutter.
/// All AI calls will be routed through the FastAPI backend adapter in Phase 2+.
abstract final class AppConfig {
  static const bool useMockRepositories = bool.fromEnvironment(
    'USE_MOCK_REPOSITORIES',
    defaultValue: false,
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8001',
  );

  static const String appVersion = '1.0.0-phase0';
}
