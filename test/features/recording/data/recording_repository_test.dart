import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meetmind/core/database/app_database.dart';
import 'package:meetmind/core/database/tables.dart';
import 'package:meetmind/core/sync/chunk_upload_queue_processor.dart';
import 'package:meetmind/features/meetings/data/meetings_upload_api.dart';
import 'package:meetmind/features/recording/data/audio_recorder_service.dart';
import 'package:meetmind/features/recording/data/recording_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioRecorderService extends Mock implements AudioRecorderService {}

class MockMeetingsUploadApi extends Mock implements MeetingsUploadApi {}

class MockChunkUploadQueueProcessor extends Mock implements ChunkUploadQueueProcessor {}

void main() {
  late AppDatabase db;
  late MockAudioRecorderService recorder;
  late MockMeetingsUploadApi uploadApi;
  late MockChunkUploadQueueProcessor chunkUploadQueueProcessor;
  late Directory tempDir;
  late RecordingRepository repository;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recorder = MockAudioRecorderService();
    uploadApi = MockMeetingsUploadApi();
    chunkUploadQueueProcessor = MockChunkUploadQueueProcessor();
    when(() => chunkUploadQueueProcessor.processQueueOnce()).thenAnswer((_) async {});
    tempDir = await Directory.systemTemp.createTemp('meetmind_test_');
    repository = RecordingRepository(
      database: db,
      recorder: recorder,
      uploadApi: uploadApi,
      chunkUploadQueueProcessor: chunkUploadQueueProcessor,
      recordingsDirResolver: () async => tempDir,
    );

    when(() => recorder.start(filePath: any(named: 'filePath'))).thenAnswer((_) async {});
    when(() => recorder.pause()).thenAnswer((_) async {});
    when(() => recorder.resume()).thenAnswer((_) async {});

    // Offline by default (never resolves) so the existing, non-streaming
    // tests below see exactly the old behavior deterministically -- a
    // registration call that actually fails or succeeds is covered by the
    // dedicated streaming tests further down.
    when(
      () => uploadApi.registerMeeting(
        meetingId: any(named: 'meetingId'),
        title: any(named: 'title'),
        startedAt: any(named: 'startedAt'),
      ),
    ).thenAnswer((_) => Completer<String>().future);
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

  // -- Streaming upload (chunked capture + upload while recording) --

  void stubSuccessfulRegistration() {
    when(
      () => uploadApi.registerMeeting(
        meetingId: any(named: 'meetingId'),
        title: any(named: 'title'),
        startedAt: any(named: 'startedAt'),
      ),
    ).thenAnswer((_) async => 'backend-meeting-1');
    when(
      () => uploadApi.startStreamingUpload(
        backendMeetingId: any(named: 'backendMeetingId'),
        contentType: any(named: 'contentType'),
      ),
    ).thenAnswer((_) async => 'audio-1');
  }

  /// The registration call runs unawaited in the background -- poll for the
  /// recording row it creates instead of guessing how many microtask turns
  /// its chain of awaits needs.
  Future<LocalRecording> waitForStreamingRecording(String meetingId) async {
    for (var i = 0; i < 100; i++) {
      final recording = await db.recordingsDao.getByMeetingId(meetingId);
      if (recording != null) return recording;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    fail('Streaming recording row for $meetingId was never created');
  }

  test('a successful registration enables streaming, and stop finalizes the last chunk', () async {
    stubSuccessfulRegistration();
    String? currentPath;
    when(() => recorder.start(filePath: any(named: 'filePath'))).thenAnswer((invocation) async {
      currentPath = invocation.namedArguments[#filePath] as String;
      File(currentPath!).writeAsBytesSync([1, 2, 3]);
    });
    when(() => recorder.stop()).thenAnswer((_) async => currentPath);

    final active = await repository.startRecording('Standup');
    final recording = await waitForStreamingRecording(active.meetingId);

    expect(recording.isStreamed, isTrue);
    expect(recording.streamingAudioId, 'audio-1');

    await repository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 5000);

    final updatedRecording = await db.recordingsDao.getById(recording.id);
    expect(updatedRecording!.recordingFinished, isTrue);
    expect(updatedRecording.durationMs, 5000);

    final chunks = await db.audioChunksDao.listForRecording(recording.id);
    expect(chunks, hasLength(1));
    expect(chunks.first.chunkIndex, 0);
    expect(chunks.first.status, UploadStatus.queued);

    // Streaming replaces the old whole-file queue entirely.
    expect(await db.uploadQueueDao.watchPending().first, isEmpty);
  });

  test('a registration failure leaves the recording non-streaming', () async {
    when(
      () => uploadApi.registerMeeting(
        meetingId: any(named: 'meetingId'),
        title: any(named: 'title'),
        startedAt: any(named: 'startedAt'),
      ),
    ).thenThrow(Exception('offline'));

    final active = await repository.startRecording('Standup');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(await db.recordingsDao.getByMeetingId(active.meetingId), isNull);

    final file = File(active.filePath)..writeAsBytesSync(List.filled(10, 0));
    when(() => recorder.stop()).thenAnswer((_) async => file.path);
    await repository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 1000);

    // Falls back to the old whole-file upload queue.
    final pending = await db.uploadQueueDao.watchPending().first;
    expect(pending, hasLength(1));
  });

  test(
    'stopping before registration finishes still tells the backend the meeting is done',
    () async {
      // Regression test: registerMeeting/startStreamingUpload run
      // unawaited in the background. If the user stops before they
      // resolve, _tryEnableStreaming's "don't resurrect" check correctly
      // skips creating a streaming session -- but the two calls above it
      // already told the backend this meeting exists and has a streaming
      // upload pending. Without telling the backend to complete it too,
      // that meeting is stuck at status=recording forever, since nothing
      // else (no chunk, no finalize-stream) will ever run for a
      // streaming session that was never created.
      final registerCompleter = Completer<String>();
      when(
        () => uploadApi.registerMeeting(
          meetingId: any(named: 'meetingId'),
          title: any(named: 'title'),
          startedAt: any(named: 'startedAt'),
        ),
      ).thenAnswer((_) => registerCompleter.future);
      when(
        () => uploadApi.startStreamingUpload(
          backendMeetingId: any(named: 'backendMeetingId'),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async => 'audio-1');
      when(
        () => uploadApi.completeMeeting(backendMeetingId: any(named: 'backendMeetingId')),
      ).thenAnswer((_) async {});
      when(() => recorder.stop()).thenAnswer((_) async => null);

      final active = await repository.startRecording('Standup');
      // The registration call is still blocked on registerCompleter here
      // -- this is the exact race: stop happens before it resolves.
      await repository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 200);

      registerCompleter.complete('backend-meeting-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verify(() => uploadApi.completeMeeting(backendMeetingId: 'backend-meeting-1')).called(1);
      expect(await db.recordingsDao.getByMeetingId(active.meetingId), isNull);
      final meeting = await db.meetingsDao.getById(active.meetingId);
      expect(meeting!.status, MeetingStatus.completed);
    },
  );

  test(
    'discarding before registration finishes does not falsely report the meeting complete, '
    'and deletes the backend meeting once registration does finish',
    () async {
      // A discarded meeting was never really "completed" -- telling the
      // backend otherwise would surface a meeting the user explicitly
      // threw away as a real one with no content. But registerMeeting
      // already told the backend this meeting exists by the time it
      // resolves -- leaving that row behind forever (see
      // _tryEnableStreaming's own comment) is the ghost-meeting regression
      // this covers: it must still be deleted once registration catches up.
      final registerCompleter = Completer<String>();
      when(
        () => uploadApi.registerMeeting(
          meetingId: any(named: 'meetingId'),
          title: any(named: 'title'),
          startedAt: any(named: 'startedAt'),
        ),
      ).thenAnswer((_) => registerCompleter.future);
      when(
        () => uploadApi.startStreamingUpload(
          backendMeetingId: any(named: 'backendMeetingId'),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async => 'audio-1');
      when(
        () => uploadApi.deleteMeeting(backendMeetingId: any(named: 'backendMeetingId')),
      ).thenAnswer((_) async {});
      when(() => recorder.stop()).thenAnswer((_) async => null);

      final active = await repository.startRecording('Standup');
      await repository.discard(active.meetingId);

      registerCompleter.complete('backend-meeting-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verifyNever(() => uploadApi.completeMeeting(backendMeetingId: any(named: 'backendMeetingId')));
      verify(() => uploadApi.deleteMeeting(backendMeetingId: 'backend-meeting-1')).called(1);
      final meeting = await db.meetingsDao.getById(active.meetingId);
      expect(meeting!.status, MeetingStatus.discarded);
    },
  );

  test('chunk rotation enqueues each finished chunk in order and keeps recording', () async {
    stubSuccessfulRegistration();
    final paths = <String>[];
    when(() => recorder.start(filePath: any(named: 'filePath'))).thenAnswer((invocation) async {
      final path = invocation.namedArguments[#filePath] as String;
      paths.add(path);
      File(path).writeAsBytesSync([1, 2, 3]);
    });
    when(() => recorder.stop()).thenAnswer((_) async => paths.isEmpty ? null : paths.last);

    final fastRepository = RecordingRepository(
      database: db,
      recorder: recorder,
      uploadApi: uploadApi,
      chunkUploadQueueProcessor: chunkUploadQueueProcessor,
      recordingsDirResolver: () async => tempDir,
      chunkRotationInterval: const Duration(milliseconds: 20),
    );

    final active = await fastRepository.startRecording('Standup');
    final recording = await waitForStreamingRecording(active.meetingId);

    await Future<void>.delayed(const Duration(milliseconds: 120));

    final chunksMidRecording = await db.audioChunksDao.listForRecording(recording.id);
    expect(chunksMidRecording.length, greaterThanOrEqualTo(2));
    for (var i = 0; i < chunksMidRecording.length; i++) {
      expect(chunksMidRecording[i].chunkIndex, i);
      expect(chunksMidRecording[i].status, UploadStatus.queued);
    }

    await fastRepository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 200);

    final finalChunks = await db.audioChunksDao.listForRecording(recording.id);
    expect(finalChunks.length, greaterThan(chunksMidRecording.length));
    final updatedRecording = await db.recordingsDao.getById(recording.id);
    expect(updatedRecording!.recordingFinished, isTrue);
  });

  test('a rotation whose stop() fails does not leave a gap in chunk indices', () async {
    // Regression test: the backend's finalize-stream used to require chunk
    // indices to be perfectly contiguous from 0, and a recorder.stop()
    // failure mid-recording used to burn an index without ever enqueuing
    // a chunk for it -- permanently stuck finalize, retried forever. The
    // fix is to reuse a failed segment's index for the next one instead.
    stubSuccessfulRegistration();
    final paths = <String>[];
    when(() => recorder.start(filePath: any(named: 'filePath'))).thenAnswer((invocation) async {
      final path = invocation.namedArguments[#filePath] as String;
      paths.add(path);
      File(path).writeAsBytesSync([1, 2, 3]);
    });

    var stopCalls = 0;
    when(() => recorder.stop()).thenAnswer((_) async {
      stopCalls++;
      // The second rotation's stop() fails outright, as if the recorder
      // threw -- no file comes back for that segment.
      if (stopCalls == 2) return null;
      return paths.isEmpty ? null : paths.last;
    });

    final fastRepository = RecordingRepository(
      database: db,
      recorder: recorder,
      uploadApi: uploadApi,
      chunkUploadQueueProcessor: chunkUploadQueueProcessor,
      recordingsDirResolver: () async => tempDir,
      chunkRotationInterval: const Duration(milliseconds: 20),
    );

    final active = await fastRepository.startRecording('Standup');
    final recording = await waitForStreamingRecording(active.meetingId);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    await fastRepository.stopAndEnqueue(meetingId: active.meetingId, elapsedMs: 200);

    final chunks = await db.audioChunksDao.listForRecording(recording.id);
    expect(chunks, isNotEmpty);
    final indices = chunks.map((c) => c.chunkIndex).toList();
    expect(indices, List<int>.generate(indices.length, (i) => i));
  });

  test(
    'discard during a streaming recording deletes the in-flight chunk file, queued rows, '
    'and the already-registered backend meeting',
    () async {
      stubSuccessfulRegistration();
      when(
        () => uploadApi.deleteMeeting(backendMeetingId: any(named: 'backendMeetingId')),
      ).thenAnswer((_) async {});
      String? currentPath;
      when(() => recorder.start(filePath: any(named: 'filePath'))).thenAnswer((invocation) async {
        currentPath = invocation.namedArguments[#filePath] as String;
        File(currentPath!).writeAsBytesSync([1, 2, 3]);
      });
      when(() => recorder.stop()).thenAnswer((_) async => currentPath);

      final active = await repository.startRecording('Standup');
      final recording = await waitForStreamingRecording(active.meetingId);

      await repository.discard(active.meetingId);

      final meeting = await db.meetingsDao.getById(active.meetingId);
      expect(meeting!.status, MeetingStatus.discarded);
      expect(await File(currentPath!).exists(), isFalse);
      expect(await db.audioChunksDao.listForRecording(recording.id), isEmpty);
      verify(() => uploadApi.deleteMeeting(backendMeetingId: 'backend-meeting-1')).called(1);
    },
  );

  test('recoverOrphanedRecordings enqueues a streaming recording\'s in-flight chunk', () async {
    const meetingId = 'orphan-stream-1';
    final startedAt = DateTime.now().subtract(const Duration(minutes: 1));
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: meetingId,
        title: 'Interrupted stream',
        startedAt: startedAt,
        status: MeetingStatus.recording,
      ),
    );

    const recordingId = 'rec-stream-1';
    await db.recordingsDao.insertRecording(
      LocalRecordingsCompanion.insert(
        id: recordingId,
        meetingId: meetingId,
        filePath: '${tempDir.path}/${meetingId}_chunk2.m4a',
        createdAt: startedAt,
      ),
    );
    await db.recordingsDao.setStreaming(id: recordingId, streamingAudioId: 'audio-1');

    for (var i = 0; i < 2; i++) {
      await db.audioChunksDao.enqueue(
        LocalAudioChunksCompanion.insert(
          id: 'chunk-$i',
          recordingId: recordingId,
          chunkIndex: i,
          filePath: '${tempDir.path}/${meetingId}_chunk$i.m4a',
          status: UploadStatus.queued,
          createdAt: startedAt,
        ),
      );
    }

    final inFlightFile = File('${tempDir.path}/${meetingId}_chunk2.m4a')
      ..writeAsBytesSync(List.filled(400, 0));
    await db.recordingRecoveryDao.startHeartbeat(
      meetingId: meetingId,
      filePath: inFlightFile.path,
      startedAt: startedAt,
    );

    await repository.recoverOrphanedRecordings();

    final meeting = await db.meetingsDao.getById(meetingId);
    expect(meeting!.status, MeetingStatus.completed);

    final chunks = await db.audioChunksDao.listForRecording(recordingId);
    expect(chunks, hasLength(3));
    expect(chunks.last.chunkIndex, 2);
    expect(chunks.last.filePath, inFlightFile.path);

    final updatedRecording = await db.recordingsDao.getById(recordingId);
    expect(updatedRecording!.recordingFinished, isTrue);
    expect(await db.recordingRecoveryDao.findOrphaned(), isEmpty);
  });

  test('recoverOrphanedRecordings discards a streaming recording that captured nothing', () async {
    const meetingId = 'orphan-stream-2';
    final startedAt = DateTime.now();
    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: meetingId,
        title: 'Never got going',
        startedAt: startedAt,
        status: MeetingStatus.recording,
      ),
    );
    const recordingId = 'rec-stream-2';
    await db.recordingsDao.insertRecording(
      LocalRecordingsCompanion.insert(
        id: recordingId,
        meetingId: meetingId,
        filePath: '${tempDir.path}/${meetingId}_chunk0.m4a',
        createdAt: startedAt,
      ),
    );
    await db.recordingsDao.setStreaming(id: recordingId, streamingAudioId: 'audio-2');

    await db.recordingRecoveryDao.startHeartbeat(
      meetingId: meetingId,
      filePath: '${tempDir.path}/does_not_exist.m4a',
      startedAt: startedAt,
    );

    await repository.recoverOrphanedRecordings();

    final meeting = await db.meetingsDao.getById(meetingId);
    expect(meeting!.status, MeetingStatus.discarded);
    expect(await db.audioChunksDao.listForRecording(recordingId), isEmpty);
  });
}
