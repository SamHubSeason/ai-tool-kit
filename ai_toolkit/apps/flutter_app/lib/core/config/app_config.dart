// Application configuration.

class AppConfig {
  // Voor nu hardcoderen we de API-base URL voor lokale development.
  static const String apiBaseUrl = 'http://localhost:8000';

  static String get apiUrl => '$apiBaseUrl/api/v1';
}

