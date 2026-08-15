/// App configuration
class AppConfig {
  AppConfig._();

  /// App name
  static const String appName = 'Money App';

  /// App version
  static const String appVersion = '1.0.0';

  /// Environment
  static const String environment = 'development';

  /// API base URL
  static const String apiBaseUrl = 'https://api.supperapp.com';

  /// Default book ID (used when no book is selected)
  static const String defaultBookId = '1';

  /// Default customer ID (used for development)
  static const String defaultCustomerId = '1';
}

/// Build configuration
class BuildConfig {
  BuildConfig._();

  static const bool debugMode = true;
  static const bool logRequests = true;
}