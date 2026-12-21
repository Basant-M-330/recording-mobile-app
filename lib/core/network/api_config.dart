import '../config/app_config.dart';

/// Backend base URL. Set it in assets/config/app_config.json
/// (see [AppConfig]) rather than passing it on the command line.
abstract final class ApiConfig {
  static String get baseUrl => AppConfig.apiBaseUrl;
}
