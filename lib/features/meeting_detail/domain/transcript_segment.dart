class TranscriptSegment {
  const TranscriptSegment({
    required this.id,
    required this.speakerId,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.language,
    required this.languageProbability,
  });

  final String id;
  final String? speakerId;
  final int startMs;
  final int endMs;
  final String text;
  final String? language;
  // faster-whisper's own confidence in `language`, 0-1. Null for
  // segments transcribed before this was tracked.
  final double? languageProbability;

  factory TranscriptSegment.fromJson(Map<String, dynamic> json) {
    return TranscriptSegment(
      id: json['id'] as String,
      speakerId: json['speaker_id'] as String?,
      startMs: json['start_ms'] as int,
      endMs: json['end_ms'] as int,
      text: json['text'] as String,
      language: json['language'] as String?,
      languageProbability: (json['language_probability'] as num?)?.toDouble(),
    );
  }
}
