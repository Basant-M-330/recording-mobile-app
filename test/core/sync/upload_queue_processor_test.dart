import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meetmind/core/connectivity/connectivity_service.dart';
import 'package:meetmind/core/database/app_database.dart';
import 'package:meetmind/core/database/tables.dart';
import 'package:meetmind/core/sync/upload_queue_processor.dart';
import 'package:meetmind/features/meetings/data/meetings_upload_api.dart';
import 'package:mocktail/mocktail.dart';

class MockMeetingsUploadApi extends Mock implements MeetingsUploadApi {}

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late AppDatabase db;
  late MockMeetingsUploadApi uploadApi;
  late MockConnectivityService connectivity;
  late UploadQueueProcessor processor;
  late File audioFile;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(File('placeholder'));
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    uploadApi = MockMeetingsUploadApi();
    connectivity = MockConnectivityService();
    when(() => connectivity.onMaybeOnline).thenAnswer((_) => const Stream.empty());
    processor = UploadQueueProcessor(database: db, uploadApi: uploadApi, connectivity: connectivity);

    audioFile = await File('${Directory.systemTemp.path}/upload_test_${DateTime.now().microsecondsSinceEpoch}.m4a')
        .writeAsBytes([1, 2, 3]);

    await db.meetingsDao.insertMeeting(
      LocalMeetingsCompanion.insert(
        id: 'm1',
        title: 'Standup',
        startedAt: DateTime(2026, 1, 1),
        status: MeetingStatus.completed,
      ),
    );
    await db.recordingsDao.insertRecording(
      LocalRecordingsCompanion.insert(
        id: 'r1',
        meetingId: 'm1',
        filePath: audioFile.path,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    await db.uploadQueueDao.enqueue(
      UploadQueueEntriesCompanion.insert(
        id: 'u1',
        recordingId: 'r1',
        status: UploadStatus.queued,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  });

  tearDown(() async {
    await db.close();
    if (await audioFile.exists()) await audioFile.delete();
  });

  test('a full successful upload marks the entry uploaded', () async {
    when(() => uploadApi.registerMeeting(
          meetingId: any(named: 'meetingId'),
          title: any(named: 'title'),
          startedAt: any(named: 'startedAt'),
          endedAt: any(named: 'endedAt'),
        )).thenAnswer((_) async => 'backend-meeting-1');
    when(() => uploadApi.requestUploadUrl(
          backendMeetingId: any(named: 'backendMeetingId'),
          contentType: any(named: 'contentType'),
        )).thenAnswer((_) async => UploadUrlInfo(uploadUrl: 'https://upload.example/x', audioId: 'audio-1'));
    when(() => uploadApi.uploadFileToUrl(
          uploadUrl: any(named: 'uploadUrl'),
          file: any(named: 'file'),
          contentType: any(named: 'contentType'),
        )).thenAnswer((_) async {});
    when(() => uploadApi.completeUpload(audioId: any(named: 'audioId'))).thenAnswer((_) async {});

    await processor.processQueueOnce();

    final pending = await db.uploadQueueDao.watchPending().first;
    expect(pending, isEmpty);
  });

  test('a failure (e.g. a transient network error) reschedules with backoff', () async {
    when(() => uploadApi.registerMeeting(
          meetingId: any(named: 'meetingId'),
          title: any(named: 'title'),
          startedAt: any(named: 'startedAt'),
          endedAt: any(named: 'endedAt'),
        )).thenThrow(Exception('404 Not Found'));

    await processor.processQueueOnce();

    final due = await db.uploadQueueDao.dueForAttempt(DateTime(2026, 1, 1));
    expect(due, isEmpty); // rescheduled into the future, not immediately due

    final farFuture = DateTime.now().add(const Duration(hours: 1));
    final dueLater = await db.uploadQueueDao.dueForAttempt(farFuture);
    expect(dueLater, hasLength(1));
    expect(dueLater.first.attempts, 1);
    expect(dueLater.first.lastError, contains('404'));

    // Still pending (not silently dropped) despite the failure.
    final pending = await db.uploadQueueDao.watchPending().first;
    expect(pending, hasLength(1));
  });

  test('does not run two drains concurrently', () async {
    when(() => uploadApi.registerMeeting(
          meetingId: any(named: 'meetingId'),
          title: any(named: 'title'),
          startedAt: any(named: 'startedAt'),
          endedAt: any(named: 'endedAt'),
        )).thenAnswer((invocation) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return 'backend-meeting-1';
    });
    when(() => uploadApi.requestUploadUrl(
          backendMeetingId: any(named: 'backendMeetingId'),
          contentType: any(named: 'contentType'),
        )).thenAnswer((_) async => UploadUrlInfo(uploadUrl: 'https://upload.example/x', audioId: 'audio-1'));
    when(() => uploadApi.uploadFileToUrl(
          uploadUrl: any(named: 'uploadUrl'),
          file: any(named: 'file'),
          contentType: any(named: 'contentType'),
        )).thenAnswer((_) async {});
    when(() => uploadApi.completeUpload(audioId: any(named: 'audioId'))).thenAnswer((_) async {});

    final first = processor.processQueueOnce();
    final second = processor.processQueueOnce();
    await Future.wait([first, second]);

    verify(() => uploadApi.registerMeeting(
          meetingId: any(named: 'meetingId'),
          title: any(named: 'title'),
          startedAt: any(named: 'startedAt'),
          endedAt: any(named: 'endedAt'),
        )).called(1);
  });
}
