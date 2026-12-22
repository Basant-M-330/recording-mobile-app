import 'package:drift/drift.dart';

/// A meeting recorded on this device. Mirrors the eventual backend
/// `meetings` table, but this row exists the instant the user hits
/// "Start meeting" — long before (if ever) it's synced.
class LocalMeetings extends Table {
  TextColumn get id => text()(); // client-generated UUID, also the sync key
  TextColumn get title => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get status => textEnum<MeetingStatus>()();
  // The backend's own meeting id (its primary key, distinct from `id`
  // above, which is only ever sent as client_meeting_id) -- set once
  // UploadQueueProcessor's registerMeeting() call succeeds. Null until
  // then: a meeting that hasn't synced yet has no transcript/speakers/
  // summary to show regardless, so null is the correct, honest state.
  TextColumn get backendId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

enum MeetingStatus { recording, completed, discarded }

/// The audio file for a meeting. One recording per meeting for now (no
/// multi-track support).
class LocalRecordings extends Table {
  TextColumn get id => text()();
  TextColumn get meetingId => text().references(LocalMeetings, #id)();
  TextColumn get filePath => text()();
  TextColumn get format => text().withDefault(const Constant('m4a'))();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get fileSizeBytes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get finalizedAt => dateTime().nullable()();
  TextColumn get audioId => text().nullable()();

  // Streaming upload (chunked capture + upload while still recording).
  // This row only exists from the start of capture, rather than only once
  // stopped, when streaming is in use -- see RecordingRepository. isStreamed
  // stays false, and the columns below stay null, for a recording that
  // fell back to the old whole-file-at-the-end flow (e.g. no network at
  // the moment recording started).
  BoolColumn get isStreamed => boolean().withDefault(const Constant(false))();
  // The backend's audio_id for this streaming upload, from
  // POST /audio/streaming/start. Chunks upload against this id.
  TextColumn get streamingAudioId => text().nullable()();
  // True once the user has stopped (or a crash-recovery pass has
  // finalized) capture, so every chunk that will ever exist for this
  // recording has been enqueued. The chunk processor uses this, combined
  // with every chunk reaching `uploaded`, to know it's safe to call
  // finalize-stream.
  BoolColumn get recordingFinished =>
      boolean().withDefault(const Constant(false))();
  // Set once finalize-stream has succeeded (or the backend reported it
  // was already finalized) -- guards against calling it twice.
  DateTimeColumn get streamingFinalizedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

enum UploadStatus { queued, uploading, uploaded, failed }

/// One chunk of a streaming (chunked-capture) recording -- the mobile-side
/// mirror of the backend's AudioChunk. Each row is both "this chunk exists
/// on disk" and "this chunk is queued for upload", drained by
/// ChunkUploadQueueProcessor the same way UploadQueueEntries is drained by
/// UploadQueueProcessor.
class LocalAudioChunks extends Table {
  TextColumn get id => text()();
  TextColumn get recordingId => text().references(LocalRecordings, #id)();
  IntColumn get chunkIndex => integer()();
  TextColumn get filePath => text()();
  TextColumn get status => textEnum<UploadStatus>()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row per recording awaiting (or having completed) upload. The actual
/// transfer mechanics (presigned URLs, S3) land in Phase 3 — this table and
/// its processor exist now so recordings are never silently lost between
/// "stopped" and "uploaded".
class UploadQueueEntries extends Table {
  TextColumn get id => text()();
  TextColumn get recordingId => text().references(LocalRecordings, #id)();
  TextColumn get status => textEnum<UploadStatus>()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A heartbeat row written while a recording is actively in progress and
/// removed on clean stop. If the app relaunches and finds one, the previous
/// recording never stopped cleanly (killed, crashed, OS-terminated).
///
/// Recovery here means finalizing whatever audio made it to disk as a
/// completed recording — not literally resuming capture into the same
/// stream, which isn't possible once the process (and the platform
/// recorder session with it) is gone.
@DataClassName('RecordingRecoveryRow')
class RecordingRecovery extends Table {
  TextColumn get meetingId => text()();
  TextColumn get filePath => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get lastHeartbeatAt => dateTime()();

  @override
  Set<Column> get primaryKey => {meetingId};
}
