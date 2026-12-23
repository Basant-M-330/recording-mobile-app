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

  Future<void> setStreaming({required String id, required String streamingAudioId}) =>
      (update(localRecordings)..where((t) => t.id.equals(id))).write(
        LocalRecordingsCompanion(
          isStreamed: const Value(true),
          streamingAudioId: Value(streamingAudioId),
        ),
      );

  Future<void> markRecordingFinished(String id) =>
      (update(localRecordings)..where((t) => t.id.equals(id)))
          .write(const LocalRecordingsCompanion(recordingFinished: Value(true)));

  Future<void> setDurationMs({required String id, required int durationMs}) =>
      (update(localRecordings)..where((t) => t.id.equals(id)))
          .write(LocalRecordingsCompanion(durationMs: Value(durationMs)));

  Future<void> markStreamingFinalized(String id) =>
      (update(localRecordings)..where((t) => t.id.equals(id)))
          .write(LocalRecordingsCompanion(streamingFinalizedAt: Value(DateTime.now())));

  Future<LocalRecording?> getById(String id) =>
      (select(localRecordings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<LocalRecording?> getByMeetingId(String meetingId) =>
      (select(localRecordings)..where((t) => t.meetingId.equals(meetingId))).getSingleOrNull();

  /// Streaming recordings whose capture is finished but haven't had
  /// finalize-stream confirmed yet -- the chunk processor checks each one's
  /// chunks and calls finalize once every chunk has uploaded.
  Future<List<LocalRecording>> findAwaitingStreamingFinalize() {
    return (select(localRecordings)
          ..where(
            (t) =>
                t.isStreamed.equals(true) &
                t.recordingFinished.equals(true) &
                t.streamingFinalizedAt.isNull(),
          ))
        .get();
  }

  Stream<int> watchTotalDurationMs() {
    final query = selectOnly(localRecordings)
      ..addColumns([localRecordings.durationMs.sum()]);
    return query.watchSingle().map((row) => row.read(localRecordings.durationMs.sum()) ?? 0);
  }
}
