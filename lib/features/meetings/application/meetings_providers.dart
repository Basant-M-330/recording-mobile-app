import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/database/tables.dart' show MeetingStatus;

/// The locally stored meeting row, keyed by its client-generated id --
/// null while the lookup is running or if no such meeting exists. Reactive,
/// so e.g. an AI-generated title written back after processing shows up
/// without the screen needing to re-fetch.
final localMeetingProvider = StreamProvider.autoDispose.family<LocalMeeting?, String>(
  (ref, meetingId) => ref.watch(appDatabaseProvider).meetingsDao.watchById(meetingId),
);

/// The locally stored recording for a meeting (one per meeting, Phase 5
/// has no multi-track support), if any exists yet.
final localRecordingForMeetingProvider =
    FutureProvider.autoDispose.family<LocalRecording?, String>(
  (ref, meetingId) => ref.watch(appDatabaseProvider).recordingsDao.getByMeetingId(meetingId),
);

final recentMeetingsProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).meetingsDao.watchAll();
});

/// [recentMeetingsProvider] filtered down to meetings the dashboard should
/// actually show -- a discarded recording is kept (not deleted) locally so
/// the meeting history screen can still list and label it, but it has no
/// real content and shouldn't appear, unlabeled, among the dashboard's
/// "Recent meetings".
final dashboardRecentMeetingsProvider = StreamProvider.autoDispose((ref) {
  return ref
      .watch(appDatabaseProvider)
      .meetingsDao
      .watchAll()
      .map((meetings) => meetings.where((m) => m.status != MeetingStatus.discarded).toList());
});

final completedMeetingsCountProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).meetingsDao.watchCompleted().map((m) => m.length);
});

final totalRecordedMsProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).recordingsDao.watchTotalDurationMs();
});

final pendingUploadsCountProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).uploadQueueDao.watchPending().map((e) => e.length);
});
