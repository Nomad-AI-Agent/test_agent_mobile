import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/storage/database_provider.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/logic/dashboard_provider.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/features/run/data/recent_urls_store.dart';
import 'package:test_agent_mobile/features/run/data/run_draft_store.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';

List<Override> appOverrides({required SharedPreferences sharedPreferences}) => [
  sharedPreferencesProvider.overrideWithValue(sharedPreferences),
  userDataCachesProvider.overrideWith(
    (ref) => [
      ref.watch(databaseUserCacheProvider),
      ref.watch(dashboardLocalDataSourceProvider),
      ref.watch(notificationsLocalDataSourceProvider),
      ref.watch(watchedRunsStoreProvider),
      ref.watch(recentUrlsStoreProvider),
      ref.watch(runDraftStoreProvider),
    ],
  ),
];
