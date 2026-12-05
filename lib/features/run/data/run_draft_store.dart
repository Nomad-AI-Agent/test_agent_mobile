import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';

/// What the user typed into the Run form and hasn't launched yet.
typedef RunDraft = ({
  String? projectId,
  bool multiRole,
  String url,
  String story,
  List<({String url, String role})> targets,
});

/// Keeps the unfinished Run form on the device, so a long story survives
/// the app being closed or killed. Cleared on launch and on sign-out.
class RunDraftStore implements UserDataCache {
  RunDraftStore(this.prefs);

  static const _key = 'run_draft_v1';

  final SharedPreferences prefs;

  RunDraft? read() {
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (
        projectId: j['projectId'] as String?,
        multiRole: j['multiRole'] as bool? ?? false,
        url: j['url'] as String? ?? '',
        story: j['story'] as String? ?? '',
        targets: [
          for (final t in (j['targets'] as List? ?? const []))
            if (t is Map)
              (
                url: t['url'] as String? ?? '',
                role: t['role'] as String? ?? '',
              ),
        ],
      );
    } catch (_) {
      return null; // unreadable (older format): start fresh
    }
  }

  /// Saves [draft], or forgets it when nothing was typed.
  void save(RunDraft draft) {
    final empty =
        draft.url.trim().isEmpty &&
        draft.story.trim().isEmpty &&
        draft.targets.every(
          (t) => t.url.trim().isEmpty && t.role.trim().isEmpty,
        );
    if (empty) {
      prefs.remove(_key);
      return;
    }
    prefs.setString(
      _key,
      jsonEncode({
        'projectId': draft.projectId,
        'multiRole': draft.multiRole,
        'url': draft.url,
        'story': draft.story,
        'targets': [
          for (final t in draft.targets) {'url': t.url, 'role': t.role},
        ],
      }),
    );
  }

  @override
  Future<void> clear() => prefs.remove(_key);
}

final runDraftStoreProvider = Provider<RunDraftStore>(
  (ref) => RunDraftStore(ref.watch(sharedPreferencesProvider)),
);
