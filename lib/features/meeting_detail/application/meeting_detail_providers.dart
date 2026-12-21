import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../auth/application/auth_providers.dart';
import '../data/meeting_detail_api.dart';
import '../domain/meeting_speaker.dart';
import '../domain/meeting_summary.dart';
import '../domain/transcript_segment.dart';

final meetingDetailApiProvider = Provider<MeetingDetailApi>((ref) {
  return MeetingDetailApi(apiClient: ref.watch(apiClientProvider));
});

final transcriptProvider =
    FutureProvider.autoDispose.family<List<TranscriptSegment>, String>((ref, meetingId) {
  return ref.watch(meetingDetailApiProvider).getTranscript(meetingId);
});

final speakersProvider =
    FutureProvider.autoDispose.family<List<MeetingSpeaker>, String>((ref, meetingId) {
  return ref.watch(meetingDetailApiProvider).getSpeakers(meetingId);
});

final summaryProvider =
    FutureProvider.autoDispose.family<MeetingSummary?, String>((ref, meetingId) {
  return ref.watch(meetingDetailApiProvider).getSummary(meetingId);
});

class SpeakerEnrollmentController {
  SpeakerEnrollmentController(this._ref);
  final Ref _ref;

  Future<void> enroll({
    required String meetingId,
    required String clusterLabel,
    required String name,
  }) async {
    await _ref.read(meetingDetailApiProvider).enrollSpeaker(
          meetingId: meetingId,
          clusterLabel: clusterLabel,
          name: name,
        );
    // The enrolled cluster's voice_profile_name (and possibly other
    // clusters, if this created a new profile other clusters could later
    // match) only reflects the enrollment once re-fetched.
    _ref.invalidate(speakersProvider(meetingId));
  }
}

final speakerEnrollmentControllerProvider = Provider<SpeakerEnrollmentController>((ref) {
  return SpeakerEnrollmentController(ref);
});

/// Playback state for one meeting's audio. isLoading covers fetching the
/// presigned URL *and* just_audio loading the stream; unavailable means
/// the backend said the upload isn't verified yet (not an error).
class PlaybackState {
  const PlaybackState({
    this.isLoading = true,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration,
    this.error,
    this.unavailable = false,
  });

  final bool isLoading;
  final bool isPlaying;
  final Duration position;
  final Duration? duration;
  final String? error;
  final bool unavailable;

  PlaybackState copyWith({
    bool? isLoading,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    String? error,
    bool? unavailable,
  }) {
    return PlaybackState(
      isLoading: isLoading ?? this.isLoading,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      error: error ?? this.error,
      unavailable: unavailable ?? this.unavailable,
    );
  }
}

class PlaybackController extends StateNotifier<PlaybackState> {
  PlaybackController(this._ref, this._audioId) : super(const PlaybackState()) {
    _init();
  }

  final Ref _ref;
  final String _audioId;
  final AudioPlayer _player = AudioPlayer();

  Future<void> _init() async {
    try {
      final url = await _ref.read(meetingDetailApiProvider).getPlaybackUrl(_audioId);
      if (url == null) {
        state = state.copyWith(isLoading: false, unavailable: true);
        return;
      }
      await _player.setUrl(url);
      _player.positionStream.listen((p) {
        if (mounted) state = state.copyWith(position: p);
      });
      _player.playerStateStream.listen((s) {
        if (mounted) state = state.copyWith(isPlaying: s.playing);
      });
      state = state.copyWith(isLoading: false, duration: _player.duration);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void togglePlay() {
    if (state.isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void seek(Duration position) => _player.seek(position);

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

final playbackControllerProvider =
    StateNotifierProvider.autoDispose.family<PlaybackController, PlaybackState, String>(
  (ref, audioId) => PlaybackController(ref, audioId),
);
