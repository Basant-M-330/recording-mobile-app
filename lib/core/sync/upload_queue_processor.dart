import 'dart:async';
import 'dart:io';

import '../database/app_database.dart';
import '../connectivity/connectivity_service.dart';
import '../../features/meetings/data/meetings_upload_api.dart';

/// Drains [UploadQueueEntries] whenever there's a connectivity signal or a
/// periodic tick, with exponential backoff on failure. Talks to the real
/// `/meetings` and `/audio/*` endpoints (see docs/backend_setup.md in the
/// meetmind-backend repo) — nothing here marks an entry "uploaded" unless
/// the backend actually confirmed it.
class UploadQueueProcessor {
  UploadQueueProcessor({
    required AppDatabase database,
    required MeetingsUploadApi uploadApi,
    required ConnectivityService connectivity,
  })  : _db = database,
        _uploadApi = uploadApi,
        _connectivity = connectivity;

  final AppDatabase _db;
  final MeetingsUploadApi _uploadApi;
  final ConnectivityService _connectivity;

  static const _maxBackoff = Duration(minutes: 30);
  static const _tickInterval = Duration(seconds: 30);

  Timer? _tickTimer;
  StreamSubscription<bool>? _connectivitySub;
  bool _processing = false;

  void start() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(_tickInterval, (_) => processQueueOnce());

    _connectivitySub?.cancel();
    _connectivitySub = _connectivity.onMaybeOnline.listen((maybeOnline) {
      if (maybeOnline) processQueueOnce();
    });
  }

  void dispose() {
    _tickTimer?.cancel();
    _connectivitySub?.cancel();
  }

  Future<void> processQueueOnce() async {
    if (_processing) return; // avoid overlapping drains from timer + connectivity firing together
    _processing = true;
    try {
      final due = await _db.uploadQueueDao.dueForAttempt(DateTime.now());
      for (final entry in due) {
        await _attempt(entry);
      }
    } finally {
      _processing = false;
    }
  }

  Future<void> _attempt(UploadQueueEntry entry) async {
    await _db.uploadQueueDao.markUploading(entry.id);

    try {
      final recording = await _db.recordingsDao.getById(entry.recordingId);
      if (recording == null) {
        throw StateError('No local recording found for queue entry ${entry.id}');
      }
      final meeting = await _db.meetingsDao.getById(recording.meetingId);
      if (meeting == null) {
        throw StateError('No local meeting found for recording ${recording.id}');
      }

      final backendMeetingId = await _uploadApi.registerMeeting(
        meetingId: meeting.id,
        title: meeting.title,
        startedAt: meeting.startedAt,
        endedAt: meeting.endedAt,
      );
      await _db.meetingsDao.setBackendId(id: meeting.id, backendId: backendMeetingId);

      const contentType = 'audio/mp4'; // m4a
      final uploadUrl = await _uploadApi.requestUploadUrl(
        backendMeetingId: backendMeetingId,
        contentType: contentType,
      );

      await _uploadApi.uploadFileToUrl(
        uploadUrl: uploadUrl.uploadUrl,
        file: File(recording.filePath),
        contentType: contentType,
      );

      await _uploadApi.completeUpload(audioId: uploadUrl.audioId);
      await _db.recordingsDao.setAudioId(id: recording.id, audioId: uploadUrl.audioId);

      await _db.uploadQueueDao.markUploaded(entry.id);
    } catch (e) {
      final attempts = entry.attempts + 1;
      final backoff = _backoffFor(attempts);
      await _db.uploadQueueDao.markFailedAndReschedule(
        id: entry.id,
        attempts: attempts,
        error: e.toString(),
        nextAttemptAt: DateTime.now().add(backoff),
      );
    }
  }

  Duration _backoffFor(int attempts) {
    final seconds = (30 * (1 << attempts.clamp(0, 10))).clamp(30, _maxBackoff.inSeconds);
    return Duration(seconds: seconds);
  }
}
