import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import 'audio_recorder_service.dart';

const _uuid = Uuid();

class ActiveRecording {
  const ActiveRecording({required this.meetingId, required this.filePath, required this.title});
  final String meetingId;
  final String filePath;
  final String title;
}

/// Orchestrates the recorder + local database so that a recording is durably
/// on disk and in SQLite (queued for upload) the moment the user hits stop —
/// never only "in memory until something crashes".
class RecordingRepository {
  RecordingRepository({
    required AppDatabase database,
    required AudioRecorderService recorder,
    Future<Directory> Function()? recordingsDirResolver,
  })  : _db = database,
        _recorder = recorder,
        _recordingsDirResolver = recordingsDirResolver ?? _defaultRecordingsDir;

  final AppDatabase _db;
  final AudioRecorderService _recorder;
  final Future<Directory> Function() _recordingsDirResolver;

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

  Future<ActiveRecording> startRecording(String title) async {
    final meetingId = _uuid.v4();
    final startedAt = DateTime.now();
    final dir = await _recordingsDir();
    final filePath = p.join(dir.path, '$meetingId.m4a');

    await _db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: meetingId,
        title: title,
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

    return ActiveRecording(meetingId: meetingId, filePath: filePath, title: title);
  }

  Future<void> pause() => _recorder.pause();

  Future<void> resume() => _recorder.resume();

  Future<void> heartbeat(String meetingId) => _db.recordingRecoveryDao.heartbeat(meetingId);

  /// Stops capture, finalizes the meeting + recording rows, and enqueues the
  /// recording for upload. [elapsedMs] comes from the controller's own
  /// timer (the authoritative "how long was this recording", since pauses
  /// mean file duration and wall-clock elapsed time can diverge).
  Future<void> stopAndEnqueue({required String meetingId, required int elapsedMs}) async {
    final filePath = await _recorder.stop();
    final endedAt = DateTime.now();

    await _db.meetingsDao.updateMeeting(
      LocalMeetingsCompanion(
        id: Value(meetingId),
        endedAt: Value(endedAt),
        status: const Value(MeetingStatus.completed),
      ),
    );

    if (filePath != null && await File(filePath).exists()) {
      await _finalizeRecordingAndEnqueue(
        meetingId: meetingId,
        filePath: filePath,
        durationMs: elapsedMs,
        createdAt: endedAt,
      );
    }

    await _db.recordingRecoveryDao.clear(meetingId);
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

  /// Discards an in-progress recording: stops capture, deletes the partial
  /// file, and marks the meeting discarded rather than completed.
  Future<void> discard(String meetingId) async {
    String? filePath;
    try {
      filePath = await _recorder.stop();
    } catch (_) {
      // Already stopped/never started cleanly — nothing left to clean up.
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
  }

  /// Called once at app startup. Any heartbeat row still present means the
  /// previous run never stopped cleanly — finalize whatever audio made it
  /// to disk (duration is approximated from file modification time, since
  /// the in-memory elapsed timer died with the process) rather than losing
  /// it or leaving it stuck forever.
  Future<void> recoverOrphanedRecordings() async {
    final orphaned = await _db.recordingRecoveryDao.findOrphaned();
    for (final row in orphaned) {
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
      await _db.recordingRecoveryDao.clear(row.meetingId);
    }
  }
}
