import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'meetings_dao.g.dart';

@DriftAccessor(tables: [LocalMeetings])
class MeetingsDao extends DatabaseAccessor<AppDatabase> with _$MeetingsDaoMixin {
  MeetingsDao(super.db);

  Future<void> insertMeeting(LocalMeetingsCompanion meeting) => into(localMeetings).insert(meeting);

  Future<void> updateMeeting(LocalMeetingsCompanion meeting) =>
      (update(localMeetings)..where((t) => t.id.equals(meeting.id.value))).write(meeting);

  Stream<List<LocalMeeting>> watchAll() {
    return (select(localMeetings)..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).watch();
  }

  Future<LocalMeeting?> getById(String id) =>
      (select(localMeetings)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Reactive version of [getById] -- used where a row can change out from
  /// under the screen showing it, e.g. the AI pipeline naming a meeting
  /// after it finishes processing (see meeting_detail_providers.dart).
  Stream<LocalMeeting?> watchById(String id) =>
      (select(localMeetings)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<void> setBackendId({required String id, required String backendId}) =>
      (update(localMeetings)..where((t) => t.id.equals(id)))
          .write(LocalMeetingsCompanion(backendId: Value(backendId)));

  Stream<List<LocalMeeting>> watchCompleted() {
    return (select(localMeetings)
          ..where((t) => t.status.equalsValue(MeetingStatus.completed))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .watch();
  }
}
