import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';

class RecentUrlsStore implements UserDataCache {
  RecentUrlsStore(this.prefs);

  static const _key = 'recent_run_urls_v1';
  static const maxUrls = 5;

  final SharedPreferences prefs;

  List<String> get urls => prefs.getStringList(_key) ?? const [];

  Future<void> remember(List<String> launched) {
    final next = <String>[
      ...launched,
      ...urls.where((u) => !launched.contains(u)),
    ];
    return prefs.setStringList(_key, next.take(maxUrls).toList());
  }

  @override
  Future<void> clear() => prefs.remove(_key);
}

final recentUrlsStoreProvider = Provider<RecentUrlsStore>(
  (ref) => RecentUrlsStore(ref.watch(sharedPreferencesProvider)),
);

/// The recent URLs the Run screen offers as shortcuts.
class RecentUrlsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    ref.watch(sessionEpochProvider); // another user: their own history
    return ref.read(recentUrlsStoreProvider).urls;
  }

  Future<void> remember(List<String> launched) async {
    final store = ref.read(recentUrlsStoreProvider);
    await store.remember(launched);
    state = store.urls;
  }
}

final recentUrlsProvider = NotifierProvider<RecentUrlsNotifier, List<String>>(
  RecentUrlsNotifier.new,
);
