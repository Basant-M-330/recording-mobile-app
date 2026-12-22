import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'audio_chunks_dao.g.dart';

@DriftAccessor(tables: [LocalAudioChunks])
class AudioChunksDao extends DatabaseAccessor<AppDatabase> with _$AudioChunksDaoMixin {
  AudioChunksDao(super.db);

  Future<void> enqueue(LocalAudioChunksCompanion chunk) => into(localAudioChunks).insert(chunk);

  Future<List<LocalAudioChunk>> dueForAttempt(DateTime now) {
    return (select(localAudioChunks)
          ..where(
            (t) =>
                t.status.equalsValue(UploadStatus.queued) &
                (t.nextAttemptAt.isNull() | t.nextAttemptAt.isSmallerOrEqualValue(now)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.chunkIndex)]))
        .get();
  }

  Future<void> markUploading(String id) {
    return (update(localAudioChunks)..where((t) => t.id.equals(id))).write(
      const LocalAudioChunksCompanion(status: Value(UploadStatus.uploading)),
    );
  }

  Future<void> markUploaded(String id) {
    return (update(localAudioChunks)..where((t) => t.id.equals(id))).write(
      const LocalAudioChunksCompanion(status: Value(UploadStatus.uploaded)),
    );
  }

  Future<void> markFailedAndReschedule({
    required String id,
    required int attempts,
    required String error,
    required DateTime nextAttemptAt,
  }) {
    return (update(localAudioChunks)..where((t) => t.id.equals(id))).write(
      LocalAudioChunksCompanion(
        status: const Value(UploadStatus.queued),
        attempts: Value(attempts),
        lastAttemptAt: Value(DateTime.now()),
        lastError: Value(error),
        nextAttemptAt: Value(nextAttemptAt),
      ),
    );
  }

  Future<int> countForRecording(String recordingId) {
    final query = selectOnly(localAudioChunks)
      ..addColumns([localAudioChunks.id.count()])
      ..where(localAudioChunks.recordingId.equals(recordingId));
    return query.map((row) => row.read(localAudioChunks.id.count()) ?? 0).getSingle();
  }

  Future<int> countNotUploaded(String recordingId) {
    final query = selectOnly(localAudioChunks)
      ..addColumns([localAudioChunks.id.count()])
      ..where(
        localAudioChunks.recordingId.equals(recordingId) &
            localAudioChunks.status.equalsValue(UploadStatus.uploaded).not(),
      );
    return query.map((row) => row.read(localAudioChunks.id.count()) ?? 0).getSingle();
  }

  Future<List<LocalAudioChunk>> listForRecording(String recordingId) {
    return (select(localAudioChunks)
          ..where((t) => t.recordingId.equals(recordingId))
          ..orderBy([(t) => OrderingTerm.asc(t.chunkIndex)]))
        .get();
  }

  Future<void> deleteForRecording(String recordingId) =>
      (delete(localAudioChunks)..where((t) => t.recordingId.equals(recordingId))).go();
}
