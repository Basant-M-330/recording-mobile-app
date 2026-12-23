import 'dart:async';
import 'dart:io';

import '../database/app_database.dart';
import '../connectivity/connectivity_service.dart';
import '../../features/meetings/data/meetings_upload_api.dart';

/// Drains [LocalAudioChunks] the same way [UploadQueueProcessor] drains
/// [UploadQueueEntries] -- connectivity/periodic-triggered, backoff on
/// failure, no overlapping drains. Once every chunk of a finished streaming
/// recording has uploaded, this also calls finalize-stream -- that's the
/// only way the backend learns the recording is complete, since chunks
/// upload independently of each other.
class ChunkUploadQueueProcessor {
  ChunkUploadQueueProcessor({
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
  static const _tickInterval = Duration(seconds: 15);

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
    if (_processing) return;
    _processing = true;
    try {
      final due = await _db.audioChunksDao.dueForAttempt(DateTime.now());
      for (final chunk in due) {
        await _attempt(chunk);
      }
      await _finalizeFinishedRecordings();
    } finally {
      _processing = false;
    }
  }

  Future<void> _attempt(LocalAudioChunk chunk) async {
    await _db.audioChunksDao.markUploading(chunk.id);

    try {
      final recording = await _db.recordingsDao.getById(chunk.recordingId);
      if (recording == null || recording.streamingAudioId == null) {
        throw StateError('No streaming recording found for chunk ${chunk.id}');
      }

      await _uploadApi.uploadChunk(
        audioId: recording.streamingAudioId!,
        chunkIndex: chunk.chunkIndex,
        file: File(chunk.filePath),
        contentType: 'audio/mp4',
      );

      await _db.audioChunksDao.markUploaded(chunk.id);
    } catch (e) {
      final attempts = chunk.attempts + 1;
      final backoff = _backoffFor(attempts);
      await _db.audioChunksDao.markFailedAndReschedule(
        id: chunk.id,
        attempts: attempts,
        error: e.toString(),
        nextAttemptAt: DateTime.now().add(backoff),
      );
    }
  }

  Future<void> _finalizeFinishedRecordings() async {
    final candidates = await _db.recordingsDao.findAwaitingStreamingFinalize();
    for (final recording in candidates) {
      final remaining = await _db.audioChunksDao.countNotUploaded(recording.id);
      if (remaining > 0) continue;

      try {
        try {
          await _uploadApi.finalizeStream(audioId: recording.streamingAudioId!);
        } on AlreadyFinalizedException {
          // Fine -- still need to confirm the meeting is marked complete
          // below, in case that part failed on a previous attempt.
        }

        // registerMeeting runs at the *start* of a streaming recording
        // (before ended_at is known) and never again, so nothing else
        // ever tells the backend this meeting actually finished -- its
        // status would stay "recording" forever without this call.
        final meeting = await _db.meetingsDao.getById(recording.meetingId);
        if (meeting?.backendId != null) {
          await _uploadApi.completeMeeting(backendMeetingId: meeting!.backendId!);
        }

        await _db.recordingsDao.markStreamingFinalized(recording.id);
      } catch (_) {
        // Leave streamingFinalizedAt null -- both calls above are
        // idempotent, so retrying the whole thing on the next drain is
        // always safe.
      }
    }
  }

  Duration _backoffFor(int attempts) {
    final seconds = (30 * (1 << attempts.clamp(0, 10))).clamp(30, _maxBackoff.inSeconds);
    return Duration(seconds: seconds);
  }
}
