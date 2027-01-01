import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/sync/chunk_upload_queue_processor.dart';
import '../../meetings/data/meetings_upload_api.dart';
import 'audio_recorder_service.dart';

const _uuid = Uuid();

class ActiveRecording {
  const ActiveRecording({required this.meetingId, required this.filePath, required this.title});
  final String meetingId;
  final String filePath;
  final String title;
}

/// How often an in-progress streaming recording rotates to a new chunk
/// file. Long enough that per-chunk overhead (the stop/start gap, one HTTP
/// request) stays small relative to the chunk; short enough that most of
/// the transcript is ready well before the user stops recording -- and,
/// now that there's a live transcript view, short enough that each line
/// shows up soon after it's spoken. 8s is the chunk size the backend's
/// own per-chunk transcribe+diarize latency was measured against (see
/// workers/celery_app.py on the backend): shorter chunks pay a bigger
/// share of transcription/diarization's fixed per-call overhead for no
/// latency benefit, since a single worker processes one chunk at a time
/// either way.
const _defaultChunkRotationInterval = Duration(seconds: 8);

/// Tracks an in-progress streaming (chunked-capture) recording. Lives only
/// in memory -- if the process dies mid-recording, recoverOrphanedRecordings
/// picks up from the database + recovery heartbeat instead.
class _StreamingSession {
  _StreamingSession({required this.recordingId});
  final String recordingId;

  /// The chunk index the *next* file to be started will use. The file
  /// currently being recorded is always `nextChunkIndex - 1`.
  int nextChunkIndex = 0;
  Timer? rotationTimer;
  bool stopped = false;
}

/// Orchestrates the recorder + local database so that a recording is durably
/// on disk and in SQLite (queued for upload) the moment the user hits stop —
/// never only "in memory until something crashes".
///
/// A recording streams -- chunks are captured (via repeated stop/start on
/// the same file-based recorder; no raw PCM handling needed, since each
/// chunk this produces is already a complete, valid file) and uploaded
/// individually while the user is still recording -- as long as the backend
/// accepted a streaming-upload registration at the moment recording
/// started. Registration is attempted exactly once, right at the start,
/// never retried mid-recording: if it fails (offline, backend down), the
/// whole recording falls back to the original single-file-at-the-end flow,
/// unchanged.
class RecordingRepository {
  RecordingRepository({
    required AppDatabase database,
    required AudioRecorderService recorder,
    required MeetingsUploadApi uploadApi,
    required ChunkUploadQueueProcessor chunkUploadQueueProcessor,
    Future<Directory> Function()? recordingsDirResolver,
    Duration chunkRotationInterval = _defaultChunkRotationInterval,
  })  : _db = database,
        _recorder = recorder,
        _uploadApi = uploadApi,
        _chunkUploadQueueProcessor = chunkUploadQueueProcessor,
        _recordingsDirResolver = recordingsDirResolver ?? _defaultRecordingsDir,
        _chunkRotationInterval = chunkRotationInterval;

  final AppDatabase _db;
  final AudioRecorderService _recorder;
  final ChunkUploadQueueProcessor _chunkUploadQueueProcessor;
  final MeetingsUploadApi _uploadApi;
  final Future<Directory> Function() _recordingsDirResolver;
  final Duration _chunkRotationInterval;

  final Map<String, _StreamingSession> _streaming = {};

  static Future<Directory> _defaultRecordingsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'recordings'));
  }

  Future<Directory> _recordingsDir() async {
    final dir = await _recordingsDirResolver();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _chunkPath(Directory dir, String meetingId, int index) =>
      p.join(dir.path, '${meetingId}_chunk$index.m4a');

  Future<ActiveRecording> startRecording(String title) async {
    final meetingId = _uuid.v4();
    final trimmedTitle = title.trim().isEmpty ? 'Untitled meeting' : title.trim();
    final startedAt = DateTime.now();
    final dir = await _recordingsDir();
    final filePath = _chunkPath(dir, meetingId, 0);

    await _db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: meetingId,
        title: trimmedTitle,
        startedAt: startedAt,
        status: MeetingStatus.recording,
      ),
    );

    await _recorder.start(filePath: filePath);

    await _db.recordingRecoveryDao.startHeartbeat(
      meetingId: meetingId,
      filePath: filePath,
      startedAt: startedAt,
    );

    unawaited(_tryEnableStreaming(meetingId: meetingId, title: trimmedTitle, startedAt: startedAt));

    return ActiveRecording(meetingId: meetingId, filePath: filePath, title: trimmedTitle);
  }

  /// Attempted exactly once, right at the start of recording. On success,
  /// capture switches into chunk rotation from this point on; on any
  /// failure this recording is left alone forever and finishes as a single
  /// file, same as before this feature existed.
  Future<void> _tryEnableStreaming({
    required String meetingId,
    required String title,
    required DateTime startedAt,
  }) async {
    const contentType = 'audio/mp4';
    try {
      final backendMeetingId = await _uploadApi.registerMeeting(
        meetingId: meetingId,
        title: title,
        startedAt: startedAt,
      );
      await _db.meetingsDao.setBackendId(id: meetingId, backendId: backendMeetingId);

      final streamingAudioId = await _uploadApi.startStreamingUpload(
        backendMeetingId: backendMeetingId,
        contentType: contentType,
      );

      // The recording may have already been stopped/discarded while we
      // were waiting on the network -- don't resurrect it. But the two
      // calls above just told the backend this meeting exists and has a
      // streaming upload pending, so bailing out here silently would
      // leave it stuck at status=recording forever: nothing else ever
      // tells the backend this meeting is done, since no chunk will ever
      // be enqueued for a streaming session that's never created (see
      // MeetingsUploadApi.completeMeeting's docstring). If the user
      // already stopped (not discarded -- a discarded meeting shouldn't
      // be reported as a real completed one), tell the backend now. If
      // the user discarded instead, while this very call was registering
      // the meeting, discard() itself had no backendId yet to delete with
      // -- it's this call's job to clean up the backend meeting it just
      // created. Both best-effort: this function's own docstring already
      // says a failure here leaves the recording no worse off than before
      // this existed.
      final meeting = await _db.meetingsDao.getById(meetingId);
      if (meeting == null || meeting.status != MeetingStatus.recording) {
        if (meeting?.status == MeetingStatus.completed) {
          try {
            await _uploadApi.completeMeeting(backendMeetingId: backendMeetingId);
          } catch (_) {
            // Best-effort -- see comment above.
          }
        } else if (meeting?.status == MeetingStatus.discarded) {
          try {
            await _uploadApi.deleteMeeting(backendMeetingId: backendMeetingId);
          } catch (_) {
            // Best-effort -- see comment above.
          }
        }
        return;
      }

      final recordingId = _uuid.v4();
      final dir = await _recordingsDir();
      await _db.recordingsDao.insertRecording(
        LocalRecordingsCompanion.insert(
          id: recordingId,
          meetingId: meetingId,
          filePath: _chunkPath(dir, meetingId, 0),
          createdAt: startedAt,
        ),
      );
      await _db.recordingsDao.setStreaming(id: recordingId, streamingAudioId: streamingAudioId);

      final session = _StreamingSession(recordingId: recordingId)..nextChunkIndex = 1;
      _streaming[meetingId] = session;
      session.rotationTimer = Timer(_chunkRotationInterval, () => _rotateChunk(meetingId));
    } catch (_) {
      // Offline, backend down, or some other transient failure -- this
      // recording stays non-streaming for its whole duration. Nothing to
      // clean up: no recording row or streaming state was created.
    }
  }

  Future<void> _rotateChunk(String meetingId) async {
    final session = _streaming[meetingId];
    if (session == null || session.stopped) return;

    String? finishedPath;
    try {
      finishedPath = await _recorder.stop();
    } catch (_) {
      finishedPath = null;
    }

    final finishedIndex = session.nextChunkIndex - 1;
    final finishedUsable = finishedPath != null && await _isUsableChunkFile(finishedPath);

    // A segment whose capture failed (stop() threw) or produced an empty
    // file never gets an index of its own. The backend finalizes chunks
    // in index order and, by the time it's asked to, the app already
    // believes every chunk it knows about has uploaded -- so a gap left
    // here would be permanent, and finalize would have nothing left to
    // wait for. Reusing the same index for the next segment keeps the
    // sequence contiguous, at the cost of losing just that one segment's
    // audio (same loss that already happens today, just without the
    // permanently-stuck recording).
    final nextIndex = finishedUsable ? session.nextChunkIndex : finishedIndex;
    final dir = await _recordingsDir();
    final nextPath = _chunkPath(dir, meetingId, nextIndex);

    try {
      await _recorder.start(filePath: nextPath);
    } catch (_) {
      // Couldn't restart capture -- no more audio will be captured for this
      // recording, but stop() still finalizes whatever chunks already
      // uploaded rather than losing them.
    }

    await _db.recordingRecoveryDao.startHeartbeat(
      meetingId: meetingId,
      filePath: nextPath,
      startedAt: DateTime.now(),
    );

    if (finishedUsable) {
      await _enqueueChunk(session: session, filePath: finishedPath, chunkIndex: finishedIndex);
    }

    session.nextChunkIndex = nextIndex + 1;
    if (!session.stopped) {
      session.rotationTimer = Timer(_chunkRotationInterval, () => _rotateChunk(meetingId));
    }
  }

  Future<bool> _isUsableChunkFile(String path) async {
    final file = File(path);
    return await file.exists() && await file.length() > 0;
  }

  Future<void> _enqueueChunk({
    required _StreamingSession session,
    required String filePath,
    required int chunkIndex,
  }) async {
    final file = File(filePath);
    if (!await file.exists() || await file.length() == 0) return;

    await _db.audioChunksDao.enqueue(
      LocalAudioChunksCompanion.insert(
        id: _uuid.v4(),
        recordingId: session.recordingId,
        chunkIndex: chunkIndex,
        filePath: filePath,
        status: UploadStatus.queued,
        createdAt: DateTime.now(),
      ),
    );
    // Without this, a chunk would sit queued for up to _tickInterval (15s)
    // before ChunkUploadQueueProcessor's own periodic timer next fires --
    // fine for a background safety net, much too slow for the live
    // transcript view, which wants each chunk uploaded (and so
    // transcribing) the moment it's ready. Fire-and-forget: any failure
    // here is retried by that same periodic timer as before.
    unawaited(_chunkUploadQueueProcessor.processQueueOnce());
  }

  Future<void> pause() => _recorder.pause();

  Future<void> resume() => _recorder.resume();

  Future<void> heartbeat(String meetingId) => _db.recordingRecoveryDao.heartbeat(meetingId);

  /// Stops capture, finalizes the meeting + recording rows, and enqueues the
  /// recording for upload. [elapsedMs] comes from the controller's own
  /// timer (the authoritative "how long was this recording", since pauses
  /// mean file duration and wall-clock elapsed time can diverge) -- only
  /// used by the non-streaming fallback path below, since a streaming
  /// recording's duration is reconstructed server-side from each chunk's
  /// real, ffprobe-measured length.
  Future<void> stopAndEnqueue({required String meetingId, required int elapsedMs}) async {
    final endedAt = DateTime.now();
    final session = _streaming.remove(meetingId);

    if (session != null) {
      await _stopStreamingSession(session, elapsedMs: elapsedMs);
    } else {
      await _stopNonStreaming(meetingId: meetingId, elapsedMs: elapsedMs, endedAt: endedAt);
    }

    await _db.meetingsDao.updateMeeting(
      LocalMeetingsCompanion(
        id: Value(meetingId),
        endedAt: Value(endedAt),
        status: const Value(MeetingStatus.completed),
      ),
    );
    await _db.recordingRecoveryDao.clear(meetingId);
  }

  Future<void> _stopStreamingSession(_StreamingSession session, {required int elapsedMs}) async {
    session.stopped = true;
    session.rotationTimer?.cancel();

    String? finishedPath;
    try {
      finishedPath = await _recorder.stop();
    } catch (_) {
      finishedPath = null;
    }

    if (finishedPath != null) {
      await _enqueueChunk(
        session: session,
        filePath: finishedPath,
        chunkIndex: session.nextChunkIndex - 1,
      );
    }

    await _db.recordingsDao.markRecordingFinished(session.recordingId);
    // Chunk rotation never tracks the recording's total length anywhere --
    // without this, a streamed recording's local row keeps durationMs null
    // forever and never counts toward the dashboard's "Recorded time".
    await _db.recordingsDao.setDurationMs(id: session.recordingId, durationMs: elapsedMs);
  }

  Future<void> _stopNonStreaming({
    required String meetingId,
    required int elapsedMs,
    required DateTime endedAt,
  }) async {
    final filePath = await _recorder.stop();

    if (filePath != null && await File(filePath).exists()) {
      await _finalizeRecordingAndEnqueue(
        meetingId: meetingId,
        filePath: filePath,
        durationMs: elapsedMs,
        createdAt: endedAt,
      );
    }
  }

  Future<void> _finalizeRecordingAndEnqueue({
    required String meetingId,
    required String filePath,
    required int durationMs,
    required DateTime createdAt,
  }) async {
    final recordingId = _uuid.v4();
    final fileSize = await File(filePath).length();

    await _db.recordingsDao.insertRecording(
      LocalRecordingsCompanion.insert(
        id: recordingId,
        meetingId: meetingId,
        filePath: filePath,
        createdAt: createdAt,
        durationMs: Value(durationMs),
        fileSizeBytes: Value(fileSize),
        finalizedAt: Value(createdAt),
      ),
    );

    await _db.uploadQueueDao.enqueue(
      UploadQueueEntriesCompanion.insert(
        id: _uuid.v4(),
        recordingId: recordingId,
        status: UploadStatus.queued,
        createdAt: createdAt,
      ),
    );
  }

  /// Discards an in-progress recording: stops capture, deletes any
  /// partial/queued chunk files (and their DB rows, so the chunk processor
  /// never tries to upload a discarded meeting's leftovers), and marks the
  /// meeting discarded rather than completed. If streaming had already
  /// registered this meeting with the backend, also tells the backend to
  /// delete it -- otherwise that server-side row (and its chunks/storage)
  /// would linger forever, still polled every 5s by any open detail screen,
  /// with nothing ever marking it done (see _tryEnableStreaming, which
  /// handles the reverse race: registration finishing after this call).
  Future<void> discard(String meetingId) async {
    final session = _streaming.remove(meetingId);
    final meeting = await _db.meetingsDao.getById(meetingId);

    String? filePath;
    try {
      filePath = await _recorder.stop();
    } catch (_) {
      // Already stopped/never started cleanly — nothing left to clean up.
    }

    if (session != null) {
      session.stopped = true;
      session.rotationTimer?.cancel();

      final chunks = await _db.audioChunksDao.listForRecording(session.recordingId);
      for (final chunk in chunks) {
        final chunkFile = File(chunk.filePath);
        if (await chunkFile.exists()) await chunkFile.delete();
      }
      await _db.audioChunksDao.deleteForRecording(session.recordingId);
    }

    if (filePath != null) {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    }

    await _db.meetingsDao.updateMeeting(
      LocalMeetingsCompanion(
        id: Value(meetingId),
        endedAt: Value(DateTime.now()),
        status: const Value(MeetingStatus.discarded),
      ),
    );
    await _db.recordingRecoveryDao.clear(meetingId);

    final backendId = meeting?.backendId;
    if (backendId != null) {
      try {
        await _uploadApi.deleteMeeting(backendMeetingId: backendId);
      } catch (_) {
        // Best-effort -- see this method's docstring.
      }
    }
  }

  /// Called once at app startup. Any heartbeat row still present means the
  /// previous run never stopped cleanly -- finalize whatever audio made it
  /// to disk rather than losing it or leaving it stuck forever. For a
  /// streaming recording, that's the in-flight chunk the heartbeat was
  /// pointing at when the app died; every earlier chunk was already
  /// durably enqueued at its own rotation, so only this last one needs
  /// recovering.
  Future<void> recoverOrphanedRecordings() async {
    final orphaned = await _db.recordingRecoveryDao.findOrphaned();
    for (final row in orphaned) {
      final recording = await _db.recordingsDao.getByMeetingId(row.meetingId);
      if (recording != null && recording.isStreamed) {
        await _recoverOrphanedStreamingChunk(row: row, recording: recording);
      } else {
        await _recoverOrphanedNonStreaming(row: row);
      }
      await _db.recordingRecoveryDao.clear(row.meetingId);
    }
  }

  Future<void> _recoverOrphanedStreamingChunk({
    required RecordingRecoveryRow row,
    required LocalRecording recording,
  }) async {
    final file = File(row.filePath);
    final hasInFlightAudio = await file.exists() && await file.length() > 0;
    final chunkCount = await _db.audioChunksDao.countForRecording(recording.id);

    if (hasInFlightAudio) {
      await _db.audioChunksDao.enqueue(
        LocalAudioChunksCompanion.insert(
          id: _uuid.v4(),
          recordingId: recording.id,
          chunkIndex: chunkCount,
          filePath: row.filePath,
          status: UploadStatus.queued,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (!hasInFlightAudio && chunkCount == 0) {
      // Nothing was ever captured for this streaming recording -- nothing
      // to finalize server-side either.
      await _db.meetingsDao.updateMeeting(
        LocalMeetingsCompanion(
          id: Value(row.meetingId),
          endedAt: Value(DateTime.now()),
          status: const Value(MeetingStatus.discarded),
        ),
      );
      return;
    }

    final endedAt = hasInFlightAudio ? (await file.stat()).modified : DateTime.now();
    await _db.meetingsDao.updateMeeting(
      LocalMeetingsCompanion(
        id: Value(row.meetingId),
        endedAt: Value(endedAt),
        status: const Value(MeetingStatus.completed),
      ),
    );
    await _db.recordingsDao.markRecordingFinished(recording.id);
  }

  Future<void> _recoverOrphanedNonStreaming({required RecordingRecoveryRow row}) async {
    final file = File(row.filePath);
    if (await file.exists()) {
      final stat = await file.stat();
      final approxDurationMs = stat.modified.difference(row.startedAt).inMilliseconds;
      await _db.meetingsDao.updateMeeting(
        LocalMeetingsCompanion(
          id: Value(row.meetingId),
          endedAt: Value(stat.modified),
          status: const Value(MeetingStatus.completed),
        ),
      );
      await _finalizeRecordingAndEnqueue(
        meetingId: row.meetingId,
        filePath: row.filePath,
        durationMs: approxDurationMs < 0 ? 0 : approxDurationMs,
        createdAt: stat.modified,
      );
    } else {
      await _db.meetingsDao.updateMeeting(
        LocalMeetingsCompanion(
          id: Value(row.meetingId),
          endedAt: Value(DateTime.now()),
          status: const Value(MeetingStatus.discarded),
        ),
      );
    }
  }
}
