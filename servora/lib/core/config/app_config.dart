/// Central configuration. Swap values per environment.
class AppConfig {
  AppConfig._();

  /// Base URL of the NestJS backend. Use 10.0.2.2 for Android emulator,
  /// localhost for iOS simulator, or your LAN IP for physical devices.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
