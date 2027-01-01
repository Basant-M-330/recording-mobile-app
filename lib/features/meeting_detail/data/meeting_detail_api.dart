import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/meeting_speaker.dart';
import '../domain/meeting_summary.dart';
import '../domain/meeting_translation.dart';
import '../domain/transcript_segment.dart';

/// Talks to the real Phase 4/5 `/meetings/{id}/...` and
/// `/audio/{id}/playback-url` endpoints (see docs/backend_setup.md in the
/// meetmind-backend repo). Nothing here fabricates a response -- a missing
/// summary or empty transcript is shown as exactly that, not papered over.
class MeetingDetailApi {
  MeetingDetailApi({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  /// The meeting's current title on the backend -- may differ from what's
  /// stored locally once the AI pipeline names it (see
  /// docs/implementation_plan.md: the app no longer asks for a title up
  /// front, so every meeting starts as "Untitled meeting" until this
  /// catches up).
  Future<String> getMeetingTitle(String meetingId) async {
    final response = await _dio.get('/meetings/$meetingId');
    return response.data['title'] as String;
  }

  /// The AI pipeline's own progress for this recording (queued,
  /// validating, awaiting_ai_pipeline, processing_ai, completed, failed)
  /// -- distinct from the transcript/summary/speakers themselves being
  /// empty, which this lets callers tell apart from "still running" (see
  /// MeetingDetailScreen's noSpeechDetected).
  Future<String?> getProcessingStatus(String audioId) async {
    final response = await _dio.get('/audio/$audioId/status');
    return response.data['processing_status'] as String?;
  }

  Future<List<TranscriptSegment>> getTranscript(String meetingId) async {
    final response = await _dio.get('/meetings/$meetingId/transcript');
    return (response.data as List)
        .cast<Map<String, dynamic>>()
        .map(TranscriptSegment.fromJson)
        .toList();
  }

  Future<List<MeetingSpeaker>> getSpeakers(String meetingId) async {
    final response = await _dio.get('/meetings/$meetingId/speakers');
    return (response.data as List)
        .cast<Map<String, dynamic>>()
        .map(MeetingSpeaker.fromJson)
        .toList();
  }

  /// Returns null when no summary exists yet (still processing, generation
  /// failed, or summarization wasn't configured) -- distinct from an
  /// error, since that's an expected, honest state.
  Future<MeetingSummary?> getSummary(String meetingId) async {
    try {
      final response = await _dio.get('/meetings/$meetingId/summary');
      return MeetingSummary.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Translates this meeting's title/summary/transcript into
  /// [language] -- cached server-side, so re-requesting the same
  /// (meeting, language) is cheap.
  Future<MeetingTranslation> translateMeeting({
    required String meetingId,
    required String language,
  }) async {
    final response = await _dio.post(
      '/meetings/$meetingId/translation',
      data: {'language': language},
    );
    return MeetingTranslation.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> enrollSpeaker({
    required String meetingId,
    required String clusterLabel,
    required String name,
  }) async {
    await _dio.post(
      '/meetings/$meetingId/speakers/$clusterLabel/enroll',
      data: {'name': name},
    );
  }

  /// Returns null if the audio isn't verified/available for playback yet
  /// (backend responds 409) rather than throwing -- callers show a
  /// "not ready" state instead of treating it as an error.
  Future<String?> getPlaybackUrl(String audioId) async {
    try {
      final response = await _dio.get('/audio/$audioId/playback-url');
      return response.data['playback_url'] as String;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) return null;
      rethrow;
    }
  }

  /// A short clip of this speaker's own voice, so the user can listen
  /// before naming them. Returns null when no preview is available yet
  /// (backend responds 404 -- no transcript segment to cut one from, or
  /// the recording isn't verified yet) rather than throwing.
  Future<String?> getSpeakerSampleUrl({
    required String meetingId,
    required String clusterLabel,
  }) async {
    try {
      final response = await _dio.get('/meetings/$meetingId/speakers/$clusterLabel/sample');
      return response.data['sample_url'] as String;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}
