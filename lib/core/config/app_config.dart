import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Per-environment values (currently just the backend base URL) read from
/// the bundled assets/config/app_config.json instead of a --dart-define
/// flag, so changing them means editing that file, not passing anything on
/// every `flutter run`/`flutter build`.
///
/// [load] must be awaited once, before anything reads [apiBaseUrl] — call it
/// at the very top of `main()`. Anything that boots the widget tree without
/// going through `main()` (the integration tests) must call it too.
abstract final class AppConfig {
  static late final String apiBaseUrl;

  static Future<void> load() async {
    final raw = await rootBundle.loadString('assets/config/app_config.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    apiBaseUrl = json['apiBaseUrl'] as String;
  }
}
