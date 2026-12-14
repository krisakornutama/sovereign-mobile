/// Configuration for the Sovereign OS backend.
///
/// Override at build time with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3001
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3001',
  );

  static String get api => '$apiBaseUrl/api';
}
