import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// One AppDatabase (and its single underlying SQLite connection) for the
/// whole app lifetime.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
