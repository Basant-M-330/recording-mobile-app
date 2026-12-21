import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/voice_profile.dart';

class VoiceLibraryApi {
  VoiceLibraryApi({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  Future<List<VoiceProfile>> listProfiles() async {
    final response = await _dio.get('/voice-profiles');
    return (response.data as List)
        .cast<Map<String, dynamic>>()
        .map(VoiceProfile.fromJson)
        .toList();
  }

  Future<void> deleteProfile(String profileId) async {
    await _dio.delete('/voice-profiles/$profileId');
  }
}
