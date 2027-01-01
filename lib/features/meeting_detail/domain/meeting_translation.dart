/// One on-demand translation of a meeting's title/summary/transcript
/// (see POST /meetings/{id}/translation) -- cached server-side per
/// (meeting, language), so re-selecting a language already picked before
/// is a cheap re-fetch, not a second LLM call.
class MeetingTranslation {
  const MeetingTranslation({
    required this.language,
    required this.title,
    required this.overview,
    required this.decisions,
    required this.actionItems,
    required this.segmentTextById,
  });

  final String language;
  final String title;
  final String overview;
  final List<String> decisions;
  final List<String> actionItems;

  /// Translated segment text keyed by the *original* transcript
  /// segment's id -- matched back to TranscriptSegment.id by the caller,
  /// not stored as a separate ordered list, so a lookup miss (e.g. the
  /// transcript grew since this translation was cached) falls back to
  /// the original text instead of misaligning by position.
  final Map<String, String> segmentTextById;

  factory MeetingTranslation.fromJson(Map<String, dynamic> json) {
    final segments = (json['segments'] as List).cast<Map<String, dynamic>>();
    return MeetingTranslation(
      language: json['language'] as String,
      title: json['title'] as String,
      overview: json['overview'] as String,
      decisions: (json['decisions'] as List).cast<String>(),
      actionItems: (json['action_items'] as List).cast<String>(),
      segmentTextById: {
        for (final segment in segments)
          segment['segment_id'] as String: segment['text'] as String,
      },
    );
  }
}
