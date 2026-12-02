import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/local_storage/app_database.dart';

/// The app's local SQLite database (Drift), shared by all features.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
