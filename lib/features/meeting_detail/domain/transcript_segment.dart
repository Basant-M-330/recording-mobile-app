class TranscriptSegment {
  const TranscriptSegment({
    required this.id,
    required this.speakerId,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.language,
  });

  final String id;
  final String? speakerId;
  final int startMs;
  final int endMs;
  final String text;
  final String? language;

  factory TranscriptSegment.fromJson(Map<String, dynamic> json) {
    return TranscriptSegment(
      id: json['id'] as String,
      speakerId: json['speaker_id'] as String?,
      startMs: json['start_ms'] as int,
      endMs: json['end_ms'] as int,
      text: json['text'] as String,
      language: json['language'] as String?,
    );
  }
}
