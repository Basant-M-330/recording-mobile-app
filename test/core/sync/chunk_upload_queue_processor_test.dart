import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meetmind/core/connectivity/connectivity_service.dart';
import 'package:meetmind/core/database/app_database.dart';
import 'package:meetmind/core/database/tables.dart';
import 'package:meetmind/core/sync/chunk_upload_queue_processor.dart';
import 'package:meetmind/features/meetings/data/meetings_upload_api.dart';
import 'package:mocktail/mocktail.dart';

class MockMeetingsUploadApi extends Mock implements MeetingsUploadApi {}

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late AppDatabase db;
  late MockMeetingsUploadApi uploadApi;
  late MockConnectivityService connectivity;
  late ChunkUploadQueueProcessor processor;
  late File chunkFile;

  setUpAll(() {
    registerFallbackValue(File('placeholder'));
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    uploadApi = MockMeetingsUploadApi();
    connectivity = MockConnectivityService();
    when(() => connectivity.onMaybeOnline).thenAnswer((_) => const Stream.empty());
    processor = ChunkUploadQueueProcessor(database: db, uploadApi: uploadApi, connectivity: connectivity);

    chunkFile = await File(
      '${Directory.systemTemp.path}/chunk_test_${DateTime.now().microsecondsSinceEpoch}.m4a',
    ).writeAsBytes([1, 2, 3]);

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
        filePath: chunkFile.path,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    await db.recordingsDao.setStreaming(id: 'r1', streamingAudioId: 'audio-1');
    await db.meetingsDao.setBackendId(id: 'm1', backendId: 'backend-m1');
  });

  tearDown(() async {
    await db.close();
    if (await chunkFile.exists()) await chunkFile.delete();
  });

  Future<void> enqueueChunk(String id, int index, {UploadStatus status = UploadStatus.queued}) {
    return db.audioChunksDao.enqueue(
      LocalAudioChunksCompanion.insert(
        id: id,
        recordingId: 'r1',
        chunkIndex: index,
        filePath: chunkFile.path,
        status: status,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  }

  test('a successful chunk upload marks it uploaded', () async {
    await enqueueChunk('c1', 0);
    when(
      () => uploadApi.uploadChunk(
        audioId: any(named: 'audioId'),
        chunkIndex: any(named: 'chunkIndex'),
        file: any(named: 'file'),
        contentType: any(named: 'contentType'),
      ),
    ).thenAnswer((_) async {});

    await processor.processQueueOnce();

    final chunks = await db.audioChunksDao.listForRecording('r1');
    expect(chunks.single.status, UploadStatus.uploaded);
  });

  test('a failed chunk upload reschedules with backoff, leaving the chunk queued', () async {
    await enqueueChunk('c1', 0);
    when(
      () => uploadApi.uploadChunk(
        audioId: any(named: 'audioId'),
        chunkIndex: any(named: 'chunkIndex'),
        file: any(named: 'file'),
        contentType: any(named: 'contentType'),
      ),
    ).thenThrow(Exception('network error'));

    await processor.processQueueOnce();

    final due = await db.audioChunksDao.dueForAttempt(DateTime(2026, 1, 1));
    expect(due, isEmpty);
    final dueLater = await db.audioChunksDao.dueForAttempt(DateTime.now().add(const Duration(hours: 1)));
    expect(dueLater, hasLength(1));
    expect(dueLater.first.attempts, 1);
    expect(dueLater.first.lastError, contains('network error'));
  });

  test('finalize-stream runs once every chunk of a finished recording has uploaded', () async {
    await db.recordingsDao.markRecordingFinished('r1');
    await enqueueChunk('c1', 0);
    await enqueueChunk('c2', 1);
    when(
      () => uploadApi.uploadChunk(
        audioId: any(named: 'audioId'),
        chunkIndex: any(named: 'chunkIndex'),
        file: any(named: 'file'),
        contentType: any(named: 'contentType'),
      ),
    ).thenAnswer((_) async {});
    when(() => uploadApi.finalizeStream(audioId: any(named: 'audioId'))).thenAnswer((_) async {});
    when(() => uploadApi.completeMeeting(backendMeetingId: any(named: 'backendMeetingId')))
        .thenAnswer((_) async {});

    await processor.processQueueOnce();

    verify(() => uploadApi.finalizeStream(audioId: 'audio-1')).called(1);
    final recording = await db.recordingsDao.getById('r1');
    expect(recording!.streamingFinalizedAt, isNotNull);
  });

  test('finalize-stream also marks the meeting complete on the backend', () async {
    // registerMeeting only ever runs at the *start* of a streaming
    // recording, before ended_at is known -- nothing else tells the
    // backend the meeting finished without this call.
    await db.recordingsDao.markRecordingFinished('r1');
    await enqueueChunk('c1', 0);
    when(
      () => uploadApi.uploadChunk(
        audioId: any(named: 'audioId'),
        chunkIndex: any(named: 'chunkIndex'),
        file: any(named: 'file'),
        contentType: any(named: 'contentType'),
      ),
    ).thenAnswer((_) async {});
    when(() => uploadApi.finalizeStream(audioId: any(named: 'audioId'))).thenAnswer((_) async {});
    when(() => uploadApi.completeMeeting(backendMeetingId: any(named: 'backendMeetingId')))
        .thenAnswer((_) async {});

    await processor.processQueueOnce();

    verify(() => uploadApi.completeMeeting(backendMeetingId: 'backend-m1')).called(1);
  });

  test('a completeMeeting failure leaves streamingFinalizedAt null for a later retry', () async {
    await db.recordingsDao.markRecordingFinished('r1');
    await enqueueChunk('c1', 0, status: UploadStatus.uploaded);
    when(() => uploadApi.finalizeStream(audioId: any(named: 'audioId'))).thenAnswer((_) async {});
    when(() => uploadApi.completeMeeting(backendMeetingId: any(named: 'backendMeetingId')))
        .thenThrow(Exception('network error'));

    await processor.processQueueOnce();

    final recording = await db.recordingsDao.getById('r1');
    expect(recording!.streamingFinalizedAt, isNull);
  });

  test('finalize-stream is not called while a chunk is still uploading/queued', () async {
    await db.recordingsDao.markRecordingFinished('r1');
    await enqueueChunk('c1', 0, status: UploadStatus.uploaded);
    await enqueueChunk('c2', 1); // still queued
    when(() => uploadApi.finalizeStream(audioId: any(named: 'audioId'))).thenAnswer((_) async {});

    await processor.processQueueOnce();

    verifyNever(() => uploadApi.finalizeStream(audioId: any(named: 'audioId')));
  });

  test('a 409 (already finalized) from finalize-stream is treated as success', () async {
    await db.recordingsDao.markRecordingFinished('r1');
    await enqueueChunk('c1', 0, status: UploadStatus.uploaded);
    when(() => uploadApi.finalizeStream(audioId: any(named: 'audioId')))
        .thenThrow(AlreadyFinalizedException());
    when(() => uploadApi.completeMeeting(backendMeetingId: any(named: 'backendMeetingId')))
        .thenAnswer((_) async {});

    await processor.processQueueOnce();

    final recording = await db.recordingsDao.getById('r1');
    expect(recording!.streamingFinalizedAt, isNotNull);
  });

  test('a finalize-stream failure leaves streamingFinalizedAt null for a later retry', () async {
    await db.recordingsDao.markRecordingFinished('r1');
    await enqueueChunk('c1', 0, status: UploadStatus.uploaded);
    when(() => uploadApi.finalizeStream(audioId: any(named: 'audioId')))
        .thenThrow(Exception('network error'));

    await processor.processQueueOnce();

    final recording = await db.recordingsDao.getById('r1');
    expect(recording!.streamingFinalizedAt, isNull);
  });

  test('does not run two drains concurrently', () async {
    await enqueueChunk('c1', 0);
    when(
      () => uploadApi.uploadChunk(
        audioId: any(named: 'audioId'),
        chunkIndex: any(named: 'chunkIndex'),
        file: any(named: 'file'),
        contentType: any(named: 'contentType'),
      ),
    ).thenAnswer((invocation) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });

    final first = processor.processQueueOnce();
    final second = processor.processQueueOnce();
    await Future.wait([first, second]);

    verify(
      () => uploadApi.uploadChunk(
        audioId: any(named: 'audioId'),
        chunkIndex: any(named: 'chunkIndex'),
        file: any(named: 'file'),
        contentType: any(named: 'contentType'),
      ),
    ).called(1);
  });
}
