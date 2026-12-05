// lib/features/run/presentation/providers/run_form_notifier.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/shared/runs/domain/commands/run_commands.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';
import 'package:test_agent_mobile/features/run/data/models/run_form_state.dart';
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';

/// The "launch a run" form. Holds plain values only; the text fields that
/// edit them own their text controllers.
class RunFormNotifier extends Notifier<RunFormState> {
  @override
  RunFormState build() {
    ref.watch(sessionEpochProvider); // a new user starts with an empty form
    return RunFormState(targets: [_newTarget()]);
  }

  static TargetRow _newTarget() => TargetRow(id: UniqueKey().toString());

  void setProject(String? id) {
    state = state.copyWith(selectedProjectId: () => id);
  }

  void setMultiRole(bool value) {
    state = state.copyWith(multiRoleEnabled: value);
  }

  void setUrl(String url) => state = state.copyWith(url: url);

  void setStory(String story) => state = state.copyWith(userStory: story);

  void updateTarget(String id, {String? url, String? role}) {
    state = state.copyWith(
      targets: [
        for (final t in state.targets)
          t.id == id ? t.copyWith(url: url, role: role) : t,
      ],
    );
  }

  void addTarget() {
    state = state.copyWith(targets: [...state.targets, _newTarget()]);
  }

  void removeTarget(String id) {
    if (state.targets.length <= 1) return;
    state = state.copyWith(
      targets: state.targets.where((t) => t.id != id).toList(),
    );
  }

  /// Creates the run on the server (POST /runs) and returns its id.
  /// Throws [RunFormException] for missing input and ApiException for
  /// server errors.
  /// Checks the input (throws [RunFormException] if something's missing),
  /// then runs [StartRunCommand]. Null when the form can't be submitted.
  Future<CommandResult<String>?> submit() async {
    if (!state.canSubmit) return null;

    final story = state.userStory.trim();
    final url = _normalizeUrl(state.url);
    final targets = state.multiRoleEnabled
        ? [
            for (final t in state.targets)
              if (t.url.trim().isNotEmpty)
                (url: _normalizeUrl(t.url), role: t.role.trim()),
          ]
        : <({String url, String? role})>[];

    if (state.multiRoleEnabled ? targets.isEmpty : url.isEmpty) {
      throw RunFormException(LocaleKeys.run_errors_urlMissing.tr());
    }
    // Catch typos here, with a clear message, instead of a vague server error.
    if (state.multiRoleEnabled) {
      for (var i = 0; i < targets.length; i++) {
        if (!isValidWebUrl(targets[i].url)) {
          throw RunFormException(
            LocaleKeys.run_errors_targetUrlInvalid.tr(
              namedArgs: {'number': '${i + 1}'},
            ),
          );
        }
      }
    } else if (!isValidWebUrl(url)) {
      throw RunFormException(LocaleKeys.run_errors_urlInvalid.tr());
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final result = await ref
          .read(commandRunnerProvider.notifier)
          .run(
            StartRunCommand(
              ref.read(runRepoProvider),
              story: story,
              url: url,
              targets: targets,
              projectId: state.selectedProjectId,
            ),
          );
      // Dashboard / History reload and show the new run.
      if (result case CommandSuccess(value: final runId)) {
        ref.read(runsRevisionProvider.notifier).bump();
        // Tell the user when it finishes, even if they go offline meanwhile.
        ref.read(watchedRunsStoreProvider).watch(runId);
      }
      return result;
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }

  /// An http(s) address with a real host: a domain with a dot
  /// (`your-app.com`), `localhost`, or an IP address. No spaces.
  static bool isValidWebUrl(String url) {
    if (url.contains(RegExp(r'\s'))) return false;
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    final host = uri.host;
    if (host.isEmpty) return false;
    if (host == 'localhost') return true;
    final labels = host.split('.');
    return labels.length >= 2 && labels.every((l) => l.isNotEmpty);
  }

  /// Adds https:// when the user typed a bare domain.
  static String _normalizeUrl(String raw) {
    final url = raw.trim();
    if (url.isEmpty) return url;
    return RegExp(r'^https?://', caseSensitive: false).hasMatch(url)
        ? url
        : 'https://$url';
  }
}

final runFormProvider = NotifierProvider<RunFormNotifier, RunFormState>(
  RunFormNotifier.new,
);

/// Input problem shown to the user before anything is sent.
class RunFormException implements Exception {
  final String message;
  const RunFormException(this.message);

  @override
  String toString() => message;
}
