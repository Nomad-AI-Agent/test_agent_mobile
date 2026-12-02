import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';

/// Runs the user started or watched live and hasn't seen finish yet. When
/// the app gets back online (or is reopened), these are checked so the user
/// learns about results that came in while they were offline / away.
class WatchedRunsStore implements UserDataCache {
  WatchedRunsStore(this.prefs, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const _key = 'watched_runs_v1';

  /// Older entries are dropped (the user won't care about it any more).
  static const maxAge = Duration(days: 2);
  static const maxRuns = 20;

  final SharedPreferences prefs;
  final DateTime Function() _now;

  /// Run ids still being watched, oldest first.
  List<String> get ids => [for (final e in _read()) e.id];

  void watch(String runId) {
    final entries = _read().where((e) => e.id != runId).toList()
      ..add((id: runId, since: _now()));
    _write(entries);
  }

  /// The user has seen the result (or it was reported): stop watching.
  void unwatch(String runId) =>
      _write(_read().where((e) => e.id != runId).toList());

  @override
  Future<void> clear() => prefs.remove(_key);

  List<({String id, DateTime since})> _read() {
    final cutoff = _now().subtract(maxAge);
    return [
      for (final raw in prefs.getStringList(_key) ?? const <String>[])
        if (_parse(raw) case final entry? when entry.since.isAfter(cutoff))
          entry,
    ];
  }

  void _write(List<({String id, DateTime since})> entries) {
    final kept = entries.length > maxRuns
        ? entries.sublist(entries.length - maxRuns)
        : entries;
    prefs.setStringList(_key, [
      for (final e in kept) '${e.since.millisecondsSinceEpoch}|${e.id}',
    ]);
  }

  static ({String id, DateTime since})? _parse(String raw) {
    final bar = raw.indexOf('|');
    final ms = bar > 0 ? int.tryParse(raw.substring(0, bar)) : null;
    if (ms == null) return null;
    return (
      id: raw.substring(bar + 1),
      since: DateTime.fromMillisecondsSinceEpoch(ms),
    );
  }
}

final watchedRunsStoreProvider = Provider<WatchedRunsStore>(
  (ref) => WatchedRunsStore(ref.watch(sharedPreferencesProvider)),
);
