import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';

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
