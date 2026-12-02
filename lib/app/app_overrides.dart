import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/storage/database_provider.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/logic/dashboard_provider.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';

/// App-level wiring of core abstractions to their implementations
/// (the composition root: the only place allowed to know every feature).
List<Override> appOverrides({required SharedPreferences sharedPreferences}) => [
  sharedPreferencesProvider.overrideWithValue(sharedPreferences),
  // Every cache holding the signed-in user's data (cleared on sign-out).
  userDataCachesProvider.overrideWith(
    (ref) => [
      ref.watch(databaseUserCacheProvider),
      ref.watch(dashboardLocalDataSourceProvider),
      ref.watch(notificationsLocalDataSourceProvider),
      ref.watch(watchedRunsStoreProvider),
    ],
  ),
];
