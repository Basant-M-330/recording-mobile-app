import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meetmind/core/database/app_database.dart';
import 'package:meetmind/core/database/tables.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('inserting and watching a meeting roundtrips', () async {
    final meeting = LocalMeetingsCompanion.insert(
      id: 'm1',
      title: 'Standup',
      startedAt: DateTime(2026, 1, 1, 9),
      status: MeetingStatus.recording,
    );
    await db.meetingsDao.insertMeeting(meeting);

    final stored = await db.meetingsDao.getById('m1');
    expect(stored, isNotNull);
    expect(stored!.title, 'Standup');
    expect(stored.status, MeetingStatus.recording);
  });

  test('watchCompleted only returns completed meetings, newest first', () async {
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: 'm1',
        title: 'Older completed',
        startedAt: DateTime(2026, 1, 1),
        status: MeetingStatus.completed,
      ),
    );
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: 'm2',
        title: 'Newer completed',
        startedAt: DateTime(2026, 1, 2),
        status: MeetingStatus.completed,
      ),
    );
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: 'm3',
        title: 'Still recording',
        startedAt: DateTime(2026, 1, 3),
        status: MeetingStatus.recording,
      ),
    );

    final completed = await db.meetingsDao.watchCompleted().first;
    expect(completed.map((m) => m.id), ['m2', 'm1']);
  });

  test('recording finalize + total duration aggregation', () async {
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: 'm1',
        title: 'Standup',
        startedAt: DateTime(2026, 1, 1),
        status: MeetingStatus.recording,
      ),
    );
    await db.recordingsDao.insertRecording(
      LocalRecordingsCompanion.insert(
        id: 'r1',
        meetingId: 'm1',
        filePath: '/tmp/r1.m4a',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await db.recordingsDao.finalizeRecording(
      id: 'r1',
      durationMs: 60000,
      fileSizeBytes: 12345,
      finalizedAt: DateTime(2026, 1, 1, 0, 1),
    );

    final recording = await db.recordingsDao.getById('r1');
    expect(recording!.durationMs, 60000);
    expect(recording.fileSizeBytes, 12345);
    expect(recording.finalizedAt, isNotNull);

    final totalMs = await db.recordingsDao.watchTotalDurationMs().first;
    expect(totalMs, 60000);
  });

  test('upload queue: enqueue, due-for-attempt, success', () async {
    await _insertMeetingAndRecording(db, meetingId: 'm1', recordingId: 'r1');

    await db.uploadQueueDao.enqueue(
      UploadQueueEntriesCompanion.insert(
        id: 'u1',
        recordingId: 'r1',
        status: UploadStatus.queued,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    final due = await db.uploadQueueDao.dueForAttempt(DateTime(2026, 1, 1));
    expect(due, hasLength(1));

    await db.uploadQueueDao.markUploading('u1');
    await db.uploadQueueDao.markUploaded('u1');

    final pending = await db.uploadQueueDao.watchPending().first;
    expect(pending, isEmpty);
  });

  test('upload queue: failure reschedules with backoff instead of giving up', () async {
    await _insertMeetingAndRecording(db, meetingId: 'm1', recordingId: 'r1');
    await db.uploadQueueDao.enqueue(
      UploadQueueEntriesCompanion.insert(
        id: 'u1',
        recordingId: 'r1',
        status: UploadStatus.queued,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    final farFuture = DateTime(2026, 1, 1).add(const Duration(minutes: 5));
    await db.uploadQueueDao.markFailedAndReschedule(
      id: 'u1',
      attempts: 1,
      error: 'Network unreachable',
      nextAttemptAt: farFuture,
    );

    // Not due yet — still waiting out the backoff window.
    final dueNow = await db.uploadQueueDao.dueForAttempt(DateTime(2026, 1, 1));
    expect(dueNow, isEmpty);

    // Due once the backoff window has passed.
    final dueLater = await db.uploadQueueDao.dueForAttempt(farFuture);
    expect(dueLater, hasLength(1));
    expect(dueLater.first.attempts, 1);
    expect(dueLater.first.lastError, 'Network unreachable');
  });

  test('recording recovery: heartbeat written then cleared on clean stop', () async {
    await db.recordingRecoveryDao.startHeartbeat(
      meetingId: 'm1',
      filePath: '/tmp/m1.m4a',
      startedAt: DateTime(2026, 1, 1),
    );

    expect(await db.recordingRecoveryDao.findOrphaned(), hasLength(1));

    await db.recordingRecoveryDao.clear('m1');

    expect(await db.recordingRecoveryDao.findOrphaned(), isEmpty);
  });
}

Future<void> _insertMeetingAndRecording(
  AppDatabase db, {
  required String meetingId,
  required String recordingId,
}) async {
  await db.meetingsDao.insertMeeting(
    LocalMeetingsCompanion.insert(
      id: meetingId,
      title: 'Standup',
      startedAt: DateTime(2026, 1, 1),
      status: MeetingStatus.completed,
    ),
  );
  await db.recordingsDao.insertRecording(
    LocalRecordingsCompanion.insert(
      id: recordingId,
      meetingId: meetingId,
      filePath: '/tmp/$recordingId.m4a',
      createdAt: DateTime(2026, 1, 1),
    ),
  );
}
