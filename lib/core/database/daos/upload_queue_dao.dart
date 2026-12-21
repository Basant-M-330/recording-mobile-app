import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'upload_queue_dao.g.dart';

@DriftAccessor(tables: [UploadQueueEntries])
class UploadQueueDao extends DatabaseAccessor<AppDatabase> with _$UploadQueueDaoMixin {
  UploadQueueDao(super.db);

  Future<void> enqueue(UploadQueueEntriesCompanion entry) =>
      into(uploadQueueEntries).insert(entry);

  Future<List<UploadQueueEntry>> dueForAttempt(DateTime now) {
    return (select(uploadQueueEntries)
          ..where(
            (t) =>
                t.status.equalsValue(UploadStatus.queued) &
                (t.nextAttemptAt.isNull() | t.nextAttemptAt.isSmallerOrEqualValue(now)),
          ))
        .get();
  }

  Future<void> markUploading(String id) {
    return (update(uploadQueueEntries)..where((t) => t.id.equals(id))).write(
      const UploadQueueEntriesCompanion(status: Value(UploadStatus.uploading)),
    );
  }

  Future<void> markUploaded(String id) {
    return (update(uploadQueueEntries)..where((t) => t.id.equals(id))).write(
      const UploadQueueEntriesCompanion(status: Value(UploadStatus.uploaded)),
    );
  }

  /// Records a failed attempt and schedules the next one with exponential
  /// backoff (capped), going back to `queued` so [dueForAttempt] picks it up
  /// again once `nextAttemptAt` has passed.
  Future<void> markFailedAndReschedule({
    required String id,
    required int attempts,
    required String error,
    required DateTime nextAttemptAt,
  }) {
    return (update(uploadQueueEntries)..where((t) => t.id.equals(id))).write(
      UploadQueueEntriesCompanion(
        status: const Value(UploadStatus.queued),
        attempts: Value(attempts),
        lastAttemptAt: Value(DateTime.now()),
        lastError: Value(error),
        nextAttemptAt: Value(nextAttemptAt),
      ),
    );
  }

  Stream<List<UploadQueueEntry>> watchPending() {
    return (select(uploadQueueEntries)
          ..where(
            (t) =>
                t.status.equalsValue(UploadStatus.queued) |
                t.status.equalsValue(UploadStatus.uploading),
          ))
        .watch();
  }
}
