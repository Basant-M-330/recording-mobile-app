import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/tables.dart';
import 'package:mobile/features/recording/data/audio_recorder_service.dart';
import 'package:mobile/features/recording/data/recording_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioRecorderService extends Mock implements AudioRecorderService {}

void main() {
  late AppDatabase db;
  late MockAudioRecorderService recorder;
  late Directory tempDir;
  late RecordingRepository repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recorder = MockAudioRecorderService();
    tempDir = await Directory.systemTemp.createTemp('meetmind_test_');
    repository = RecordingRepository(
      database: db,
      recorder: recorder,
      recordingsDirResolver: () async => tempDir,
    );

    when(() => recorder.start(filePath: any(named: 'filePath'))).thenAnswer((_) async {});
    when(() => recorder.pause()).thenAnswer((_) async {});
    when(() => recorder.resume()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  test('startRecording creates a recording meeting and a recovery heartbeat', () async {
    final active = await repository.startRecording('Standup');

    expect(active.title, 'Standup');
    verify(() => recorder.start(filePath: active.filePath)).called(1);

    final meeting = await db.meetingsDao.getById(active.meetingId);
    expect(meeting!.status, MeetingStatus.recording);

    final orphaned = await db.recordingRecoveryDao.findOrphaned();
    expect(orphaned, hasLength(1));
    expect(orphaned.first.meetingId, active.meetingId);
  });

  test('stopAndEnqueue finalizes the recording and queues it for upload', () async {
    final active = await repository.startRecording('Standup');
    final file = File(active.filePath)..writeAsBytesSync(List.filled(2048, 0));
    when(() => recorder.stop()).thenAnswer((_) async => file.path);

    await repository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 65000);

    final meeting = await db.meetingsDao.getById(active.meetingId);
    expect(meeting!.status, MeetingStatus.completed);
    expect(meeting.endedAt, isNotNull);

    final recording = await db.recordingsDao.getByMeetingId(active.meetingId);
    expect(recording, isNotNull);
    expect(recording!.durationMs, 65000);
    expect(recording.fileSizeBytes, 2048);

    final pending = await db.uploadQueueDao.watchPending().first;
    expect(pending, hasLength(1));
    expect(pending.first.recordingId, recording.id);
    expect(pending.first.status, UploadStatus.queued);

    expect(await db.recordingRecoveryDao.findOrphaned(), isEmpty);
  });

  test('stopAndEnqueue with no audio file still completes the meeting, queues nothing', () async {
    final active = await repository.startRecording('Empty meeting');
    when(() => recorder.stop()).thenAnswer((_) async => null);

    await repository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 0);

    final meeting = await db.meetingsDao.getById(active.meetingId);
    expect(meeting!.status, MeetingStatus.completed);
    expect(await db.uploadQueueDao.watchPending().first, isEmpty);
  });

  test('discard deletes the partial file and marks the meeting discarded', () async {
    final active = await repository.startRecording('Mistake');
    final file = File(active.filePath)..writeAsBytesSync([1, 2, 3]);
    when(() => recorder.stop()).thenAnswer((_) async => file.path);

    await repository.discard(active.meetingId);

    expect(await file.exists(), isFalse);
    final meeting = await db.meetingsDao.getById(active.meetingId);
    expect(meeting!.status, MeetingStatus.discarded);
    expect(await db.recordingRecoveryDao.findOrphaned(), isEmpty);
  });

  test('recoverOrphanedRecordings finalizes audio left behind by a killed app', () async {
    const meetingId = 'orphan-1';
    final startedAt = DateTime.now().subtract(const Duration(minutes: 2));
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: meetingId,
        title: 'Interrupted',
        startedAt: startedAt,
        status: MeetingStatus.recording,
      ),
    );
    final file = File('${tempDir.path}/$meetingId.m4a')..writeAsBytesSync(List.filled(500, 0));
    await db.recordingRecoveryDao.startHeartbeat(
      meetingId: meetingId,
      filePath: file.path,
      startedAt: startedAt,
    );

    await repository.recoverOrphanedRecordings();

    final meeting = await db.meetingsDao.getById(meetingId);
    expect(meeting!.status, MeetingStatus.completed);

    final recording = await db.recordingsDao.getByMeetingId(meetingId);
    expect(recording, isNotNull);
    expect(recording!.fileSizeBytes, 500);

    expect(await db.uploadQueueDao.watchPending().first, hasLength(1));
    expect(await db.recordingRecoveryDao.findOrphaned(), isEmpty);
  });

  test('recoverOrphanedRecordings discards the meeting when no audio survived', () async {
    const meetingId = 'orphan-2';
    final startedAt = DateTime.now();
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: meetingId,
        title: 'Never got going',
        startedAt: startedAt,
        status: MeetingStatus.recording,
      ),
    );
    await db.recordingRecoveryDao.startHeartbeat(
      meetingId: meetingId,
      filePath: '${tempDir.path}/does_not_exist.m4a',
      startedAt: startedAt,
    );

    await repository.recoverOrphanedRecordings();

    final meeting = await db.meetingsDao.getById(meetingId);
    expect(meeting!.status, MeetingStatus.discarded);
    expect(await db.recordingRecoveryDao.findOrphaned(), isEmpty);
  });
}
