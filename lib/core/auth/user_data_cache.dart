import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Anything that stores the signed-in user's data on the device (offline
/// caches). All of them are cleared when a session ends, so the next user
/// never sees the previous user's data.
abstract interface class UserDataCache {
  Future<void> clear();
}

/// Every user-data cache in the app. Core only knows the interface; the app
/// root (main.dart) registers the feature caches by overriding this.
final userDataCachesProvider = Provider<List<UserDataCache>>((ref) => const []);

/// Clears every registered cache. Failures are ignored: signing out must
/// always succeed.
Future<void> clearUserData(List<UserDataCache> caches) async {
  for (final cache in caches) {
    try {
      await cache.clear();
    } catch (_) {}
  }
}
