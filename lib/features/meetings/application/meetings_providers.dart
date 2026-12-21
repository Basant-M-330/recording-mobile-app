import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';

/// The locally stored meeting row, keyed by its client-generated id --
/// null while the lookup is running or if no such meeting exists.
final localMeetingProvider = FutureProvider.autoDispose.family<LocalMeeting?, String>(
  (ref, meetingId) => ref.watch(appDatabaseProvider).meetingsDao.getById(meetingId),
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

final completedMeetingsCountProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).meetingsDao.watchCompleted().map((m) => m.length);
});

final totalRecordedMsProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).recordingsDao.watchTotalDurationMs();
});

final pendingUploadsCountProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(appDatabaseProvider).uploadQueueDao.watchPending().map((e) => e.length);
});
