import 'package:flutter_test/flutter_test.dart';
import 'package:meetmind/features/meeting_detail/domain/transcript_segment.dart';

void main() {
  test('fromJson parses language and language_probability', () {
    final segment = TranscriptSegment.fromJson({
      'id': 'seg-1',
      'speaker_id': 'spk-1',
      'start_ms': 0,
      'end_ms': 1200,
      'text': 'नमस्ते, कैसे हैं आप?',
      'language': 'hi',
      'language_probability': 0.93,
    });

    expect(segment.language, 'hi');
    expect(segment.languageProbability, closeTo(0.93, 1e-9));
    expect(segment.text, 'नमस्ते, कैसे हैं आप?');
  });

  test('fromJson tolerates missing language fields (segments from before they existed)', () {
    final segment = TranscriptSegment.fromJson({
      'id': 'seg-2',
      'speaker_id': null,
      'start_ms': 0,
      'end_ms': 500,
      'text': 'hello',
      'language': null,
    });

    expect(segment.language, isNull);
    expect(segment.languageProbability, isNull);
  });
}
