import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../data/voice_library_api.dart';
import '../domain/voice_profile.dart';

final voiceLibraryApiProvider = Provider<VoiceLibraryApi>((ref) {
  return VoiceLibraryApi(apiClient: ref.watch(apiClientProvider));
});

final voiceProfilesProvider = FutureProvider.autoDispose<List<VoiceProfile>>((ref) {
  return ref.watch(voiceLibraryApiProvider).listProfiles();
});

class VoiceLibraryController {
  VoiceLibraryController(this._ref);
  final Ref _ref;

  Future<void> deleteProfile(String profileId) async {
    await _ref.read(voiceLibraryApiProvider).deleteProfile(profileId);
    _ref.invalidate(voiceProfilesProvider);
  }
}

final voiceLibraryControllerProvider = Provider<VoiceLibraryController>((ref) {
  return VoiceLibraryController(ref);
});
