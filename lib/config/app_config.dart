class AppConfig {
  AppConfig._();

  // Default URL backend (diperbarui setelah deploy Railway; bisa di-override via --dart-define=API_BASE_URL=...)
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://rawatkebun-backend-production.up.railway.app',
  );

  // Opsional: Google OAuth Web/Server Client ID untuk Google Calendar API langsung
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
