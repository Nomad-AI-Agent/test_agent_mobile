import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

/// Received notifications, kept on the device (newest first, capped).
///
/// Two isolates write here: the app, and Firebase's background handler when
/// a push arrives while the app is closed. To never lose a message:
/// * the background isolate only writes its own key per message
///   ([addToInbox]), never the shared list;
/// * the app moves those inbox entries into the list whenever it reads, and
///   runs its own read-modify-write steps one at a time.
class NotificationsLocalDataSource implements UserDataCache {
  NotificationsLocalDataSource(this.prefs);

  static const key = 'notifications_v1';
  static const inboxPrefix = 'notifications_inbox_';
  static const maxStored = 100;

  final SharedPreferences prefs;

  /// Serializes this isolate's writes (each waits for the previous one).
  Future<void> _lock = Future.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _lock.then((_) => action());
    _lock = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<List<AppNotification>> getAll() => _serial(() async {
    await prefs.reload(); // see the background isolate's writes
    return _mergeInbox();
  });

  Future<void> saveAll(List<AppNotification> items) =>
      _serial(() => _write(items));

  /// App isolate: adds [notification] at the top. A duplicate of something
  /// already stored (same id) is ignored, so e.g. an invitation you already
  /// answered isn't reset to pending by a repeated push.
  Future<void> add(AppNotification notification) => _serial(() async {
    final items = await _mergeInbox();
    if (items.any((n) => n.id == notification.id)) return;
    await _write([notification, ...items]);
  });

  /// Applies [change] to the stored list as one step.
  Future<void> update(
    List<AppNotification> Function(List<AppNotification>) change,
  ) => _serial(() async => _write(change(await _mergeInbox())));

  /// Background isolate: records a message under its own key, so it can't
  /// overwrite (or be overwritten by) the app's writes.
  Future<void> addToInbox(AppNotification notification) => prefs.setString(
    '$inboxPrefix${notification.id}',
    jsonEncode(notification.toJson()),
  );

  @override
  Future<void> clear() => _serial(() async {
    for (final k in prefs.getKeys().where((k) => k.startsWith(inboxPrefix))) {
      await prefs.remove(k);
    }
    await prefs.remove(key);
  });

  /// Moves inbox entries into the list (dedup by id), deletes their keys,
  /// and returns the merged list, newest first.
  Future<List<AppNotification>> _mergeInbox() async {
    final items = decode(prefs.getString(key));
    final inboxKeys = prefs
        .getKeys()
        .where((k) => k.startsWith(inboxPrefix))
        .toList();
    if (inboxKeys.isEmpty) return items;

    final incoming = <AppNotification>[];
    for (final k in inboxKeys) {
      try {
        incoming.add(
          AppNotification.fromJson(
            jsonDecode(prefs.getString(k)!) as Map<String, dynamic>,
          ),
        );
      } catch (_) {
        // unreadable entry: drop it
      }
    }
    final known = {for (final n in items) n.id};
    final merged = [...incoming.where((n) => !known.contains(n.id)), ...items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    await _write(merged); // save the list before deleting the inbox keys
    for (final k in inboxKeys) {
      await prefs.remove(k);
    }
    return merged.take(maxStored).toList();
  }

  Future<void> _write(List<AppNotification> items) =>
      prefs.setString(key, encode(items.take(maxStored).toList()));

  static List<AppNotification> decode(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final item in list)
          AppNotification.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      return []; // corrupt store: start fresh rather than crash
    }
  }

  static String encode(List<AppNotification> items) =>
      jsonEncode([for (final n in items) n.toJson()]);
}
