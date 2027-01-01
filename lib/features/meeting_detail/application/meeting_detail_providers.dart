import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../voice_library/application/voice_library_providers.dart';
import '../data/meeting_detail_api.dart';
import '../domain/meeting_speaker.dart';
import '../domain/meeting_summary.dart';
import '../domain/meeting_translation.dart';
import '../domain/transcript_segment.dart';

final meetingDetailApiProvider = Provider<MeetingDetailApi>((ref) {
  return MeetingDetailApi(apiClient: ref.watch(apiClientProvider));
});

final transcriptProvider = FutureProvider.autoDispose
    .family<List<TranscriptSegment>, String>((ref, meetingId) {
      return ref.watch(meetingDetailApiProvider).getTranscript(meetingId);
    });

final transcriptLanguageProvider = StateProvider.autoDispose
    .family<String?, String>((ref, meetingId) => null);

final transcriptTranslationProvider = FutureProvider.autoDispose
    .family<MeetingTranslation, ({String meetingId, String language})>((
      ref,
      args,
    ) {
      return ref
          .watch(meetingDetailApiProvider)
          .translateMeeting(meetingId: args.meetingId, language: args.language);
    });

final speakersProvider = FutureProvider.autoDispose
    .family<List<MeetingSpeaker>, String>((ref, meetingId) {
      return ref.watch(meetingDetailApiProvider).getSpeakers(meetingId);
    });

/// The AI pipeline's own progress (queued/validating/.../completed/failed)
/// for this recording's audio -- see MeetingDetailScreen.noSpeechDetected,
/// which uses this to tell "still processing" apart from "finished, but
/// found nothing to transcribe" instead of leaving every empty section
/// sounding like it might just still be running.
final processingStatusProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, audioId) {
      return ref.watch(meetingDetailApiProvider).getProcessingStatus(audioId);
    });

final summaryProvider = FutureProvider.autoDispose
    .family<MeetingSummary?, String>((ref, meetingId) {
      return ref.watch(meetingDetailApiProvider).getSummary(meetingId);
    });

/// Pulls the meeting's current title down from the backend and writes it
/// into the local row -- fire-and-forget from the screen's point of view,
/// since `localMeetingProvider` is a reactive stream and will pick up the
/// write on its own. A no-op once the backend title has already landed
/// locally (an idle meeting whose AI pipeline hasn't finished yet just
/// gets the same "Untitled meeting" written back).
final meetingTitleSyncProvider = FutureProvider.autoDispose
    .family<void, ({String localMeetingId, String backendId})>((
      ref,
      ids,
    ) async {
      final title = await ref
          .watch(meetingDetailApiProvider)
          .getMeetingTitle(ids.backendId);
      if (title.isEmpty) return;
      await ref
          .watch(appDatabaseProvider)
          .meetingsDao
          .updateMeeting(
            LocalMeetingsCompanion(
              id: Value(ids.localMeetingId),
              title: Value(title),
            ),
          );
    });

class SpeakerEnrollmentController {
  SpeakerEnrollmentController(this._ref);
  final Ref _ref;

  Future<void> enroll({
    required String meetingId,
    required String clusterLabel,
    required String name,
  }) async {
    await _ref
        .read(meetingDetailApiProvider)
        .enrollSpeaker(
          meetingId: meetingId,
          clusterLabel: clusterLabel,
          name: name,
        );
    // The enrolled cluster's voice_profile_name (and possibly other
    // clusters, if this created a new profile other clusters could later
    // match) only reflects the enrollment once re-fetched.
    _ref.invalidate(speakersProvider(meetingId));
    // Enrolling creates or updates a voice profile server-side -- the
    // dashboard/voice library's count of saved voices is wrong until this
    // is re-fetched too.
    _ref.invalidate(voiceProfilesProvider);
  }
}

final speakerEnrollmentControllerProvider =
    Provider<SpeakerEnrollmentController>((ref) {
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
      final url = await _ref
          .read(meetingDetailApiProvider)
          .getPlaybackUrl(_audioId);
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

final playbackControllerProvider = StateNotifierProvider.autoDispose
    .family<PlaybackController, PlaybackState, String>(
      (ref, audioId) => PlaybackController(ref, audioId),
    );

/// Playback state for a speaker's voice-preview clip (see
/// SpeakerSampleController). Unlike PlaybackState this fetches the sample
/// lazily -- only once the user actually asks to listen -- since
/// generating a sample means real ffmpeg work on the backend the first
/// time it's requested for a given speaker.
class SpeakerSampleState {
  const SpeakerSampleState({
    this.isLoading = false,
    this.isPlaying = false,
    this.unavailable = false,
    this.error,
  });

  final bool isLoading;
  final bool isPlaying;
  final bool unavailable;
  final String? error;

  SpeakerSampleState copyWith({
    bool? isLoading,
    bool? isPlaying,
    bool? unavailable,
    String? error,
  }) {
    return SpeakerSampleState(
      isLoading: isLoading ?? this.isLoading,
      isPlaying: isPlaying ?? this.isPlaying,
      unavailable: unavailable ?? this.unavailable,
      error: error,
    );
  }
}

class SpeakerSampleController extends StateNotifier<SpeakerSampleState> {
  SpeakerSampleController(this._ref, this._meetingId, this._clusterLabel)
    : super(const SpeakerSampleState());

  final Ref _ref;
  final String _meetingId;
  final String _clusterLabel;
  final AudioPlayer _player = AudioPlayer();
  String? _loadedUrl;

  /// Toggles play/pause. Fetches the sample URL (and asks the backend to
  /// generate the clip, if nobody's asked for this speaker yet) on the
  /// first tap only -- later taps just toggle the already-loaded player.
  Future<void> toggle() async {
    if (state.isPlaying) {
      await _player.pause();
      return;
    }
    if (_loadedUrl != null) {
      await _player.play();
      return;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final url = await _ref
          .read(meetingDetailApiProvider)
          .getSpeakerSampleUrl(
            meetingId: _meetingId,
            clusterLabel: _clusterLabel,
          );
      if (url == null) {
        state = state.copyWith(isLoading: false, unavailable: true);
        return;
      }
      _loadedUrl = url;
      await _player.setUrl(url);
      _player.playerStateStream.listen((s) {
        if (mounted) {
          state = state.copyWith(isPlaying: s.playing);
          if (s.processingState == ProcessingState.completed) {
            _player.seek(Duration.zero);
            state = state.copyWith(isPlaying: false);
          }
        }
      });
      state = state.copyWith(isLoading: false);
      await _player.play();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

final speakerSampleControllerProvider = StateNotifierProvider.autoDispose
    .family<
      SpeakerSampleController,
      SpeakerSampleState,
      ({String meetingId, String clusterLabel})
    >(
      (ref, ids) =>
          SpeakerSampleController(ref, ids.meetingId, ids.clusterLabel),
    );
