/// Backend base URL. Override at build time with:
/// --dart-define=API_BASE_URL=https://api.meetmind.example.com
abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
}
