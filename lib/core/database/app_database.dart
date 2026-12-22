import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/audio_chunks_dao.dart';
import 'daos/meetings_dao.dart';
import 'daos/recording_recovery_dao.dart';
import 'daos/recordings_dao.dart';
import 'daos/upload_queue_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [LocalMeetings, LocalRecordings, UploadQueueEntries, RecordingRecovery, LocalAudioChunks],
  daos: [MeetingsDao, RecordingsDao, UploadQueueDao, RecordingRecoveryDao, AudioChunksDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests: pass an in-memory executor instead of the real file-backed one.
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(localMeetings, localMeetings.backendId);
          }
          if (from < 3) {
            await m.addColumn(localRecordings, localRecordings.audioId);
          }
          if (from < 4) {
            await m.addColumn(localRecordings, localRecordings.isStreamed);
            await m.addColumn(localRecordings, localRecordings.streamingAudioId);
            await m.addColumn(localRecordings, localRecordings.recordingFinished);
            await m.addColumn(localRecordings, localRecordings.streamingFinalizedAt);
            await m.createTable(localAudioChunks);
          }
        },
      );
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'meetmind');
}
