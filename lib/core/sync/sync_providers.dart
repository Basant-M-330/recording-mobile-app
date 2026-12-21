import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/meetings/data/meetings_upload_api.dart';
import '../connectivity/connectivity_service.dart';
import '../database/database_providers.dart';
import 'upload_queue_processor.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) => ConnectivityService());

final meetingsUploadApiProvider = Provider<MeetingsUploadApi>((ref) {
  return MeetingsUploadApi(apiClient: ref.watch(apiClientProvider));
});

final uploadQueueProcessorProvider = Provider<UploadQueueProcessor>((ref) {
  final processor = UploadQueueProcessor(
    database: ref.watch(appDatabaseProvider),
    uploadApi: ref.watch(meetingsUploadApiProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
  ref.onDispose(processor.dispose);
  return processor;
});
