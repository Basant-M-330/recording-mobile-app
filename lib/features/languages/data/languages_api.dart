import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/language.dart';

/// GET /languages -- static reference data, same for every user, so this
/// has no per-user or per-meeting parameters.
class LanguagesApi {
  LanguagesApi({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  Future<List<Language>> getLanguages() async {
    final response = await _dio.get('/languages');
    return (response.data as List).cast<Map<String, dynamic>>().map(Language.fromJson).toList();
  }
}
