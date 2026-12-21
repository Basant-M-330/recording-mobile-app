import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'recordings_dao.g.dart';

@DriftAccessor(tables: [LocalRecordings])
class RecordingsDao extends DatabaseAccessor<AppDatabase> with _$RecordingsDaoMixin {
  RecordingsDao(super.db);

  Future<void> insertRecording(LocalRecordingsCompanion recording) =>
      into(localRecordings).insert(recording);

  Future<void> finalizeRecording({
    required String id,
    required int durationMs,
    required int fileSizeBytes,
    required DateTime finalizedAt,
  }) {
    return (update(localRecordings)..where((t) => t.id.equals(id))).write(
      LocalRecordingsCompanion(
        durationMs: Value(durationMs),
        fileSizeBytes: Value(fileSizeBytes),
        finalizedAt: Value(finalizedAt),
      ),
    );
  }

  Future<void> setAudioId({required String id, required String audioId}) =>
      (update(localRecordings)..where((t) => t.id.equals(id)))
          .write(LocalRecordingsCompanion(audioId: Value(audioId)));

  Future<LocalRecording?> getById(String id) =>
      (select(localRecordings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<LocalRecording?> getByMeetingId(String meetingId) =>
      (select(localRecordings)..where((t) => t.meetingId.equals(meetingId))).getSingleOrNull();

  Stream<int> watchTotalDurationMs() {
    final query = selectOnly(localRecordings)
      ..addColumns([localRecordings.durationMs.sum()]);
    return query.watchSingle().map((row) => row.read(localRecordings.durationMs.sum()) ?? 0);
  }
}
