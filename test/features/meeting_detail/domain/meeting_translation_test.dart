import 'package:flutter_test/flutter_test.dart';
import 'package:meetmind/features/meeting_detail/domain/meeting_translation.dart';

void main() {
  test('fromJson maps segments by their original segment id', () {
    final translation = MeetingTranslation.fromJson({
      'id': 'tr-1',
      'language': 'hi',
      'title': 'स्टैंडअप',
      'overview': 'एक संक्षिप्त स्टैंडअप।',
      'decisions': ['शुक्रवार को भेजें'],
      'action_items': [],
      'segments': [
        {'segment_id': 'seg-a', 'text': 'चलो शुक्रवार को भेजते हैं।'},
        {'segment_id': 'seg-b', 'text': 'सहमत।'},
      ],
      'created_at': '2026-01-01T00:00:00Z',
    });

    expect(translation.language, 'hi');
    expect(translation.title, 'स्टैंडअप');
    expect(translation.segmentTextById['seg-a'], 'चलो शुक्रवार को भेजते हैं।');
    expect(translation.segmentTextById['seg-b'], 'सहमत।');
    expect(translation.segmentTextById.containsKey('seg-c'), isFalse);
  });
}
