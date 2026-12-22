import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/sync/sync_providers.dart';
import '../features/recording/application/recording_providers.dart';

/// Runs once per app launch: recovers any recording left orphaned by a
/// previous run that didn't stop cleanly, then starts the upload queue
/// processor. Read (don't just create) this provider once near app startup.
final appBootstrapProvider = FutureProvider<void>((ref) async {
  await ref.read(recordingRepositoryProvider).recoverOrphanedRecordings();
  ref.read(uploadQueueProcessorProvider).start();
  ref.read(chunkUploadQueueProcessorProvider).start();
});
