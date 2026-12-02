import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/storage/app_database.dart';

/// The app's local SQLite database (Drift), shared by all features.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// The offline database as a [UserDataCache].
final databaseUserCacheProvider = Provider<UserDataCache>(
  (ref) => _DatabaseUserCache(ref.watch(appDatabaseProvider)),
);

class _DatabaseUserCache implements UserDataCache {
  _DatabaseUserCache(this.db);

  final AppDatabase db;

  @override
  Future<void> clear() => db.clearUserData();
}
