import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'recording_recovery_dao.g.dart';

@DriftAccessor(tables: [RecordingRecovery])
class RecordingRecoveryDao extends DatabaseAccessor<AppDatabase> with _$RecordingRecoveryDaoMixin {
  RecordingRecoveryDao(super.db);

  Future<void> startHeartbeat({
    required String meetingId,
    required String filePath,
    required DateTime startedAt,
  }) {
    return into(recordingRecovery).insertOnConflictUpdate(
      RecordingRecoveryCompanion.insert(
        meetingId: meetingId,
        filePath: filePath,
        startedAt: startedAt,
        lastHeartbeatAt: startedAt,
      ),
    );
  }

  Future<void> heartbeat(String meetingId) {
    return (update(recordingRecovery)..where((t) => t.meetingId.equals(meetingId))).write(
      RecordingRecoveryCompanion(lastHeartbeatAt: Value(DateTime.now())),
    );
  }

  Future<void> clear(String meetingId) =>
      (delete(recordingRecovery)..where((t) => t.meetingId.equals(meetingId))).go();

  /// Any row still here at startup belongs to a recording that never
  /// stopped cleanly.
  Future<List<RecordingRecoveryRow>> findOrphaned() => select(recordingRecovery).get();
}
