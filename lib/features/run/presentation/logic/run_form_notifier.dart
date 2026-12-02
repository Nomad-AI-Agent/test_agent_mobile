// lib/features/run/presentation/providers/run_form_notifier.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/run/presentation/run_provider.dart';
import 'package:test_agent_mobile/core/run/presentation/runs_revision_provider.dart';
import 'package:test_agent_mobile/features/run/data/models/run_form_state.dart';
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';

class RunFormNotifier extends Notifier<RunFormState> {
  final TextEditingController urlController = TextEditingController();
  final TextEditingController userStoryController = TextEditingController();

  @override
  RunFormState build() {
    userStoryController.addListener(_onUserStoryChanged);

    ref.onDispose(() {
      urlController.dispose();
      userStoryController.removeListener(_onUserStoryChanged);
      userStoryController.dispose();
      for (final t in state.targets) {
        t.dispose();
      }
    });

    return RunFormState(targets: [TargetRow(id: UniqueKey().toString())]);
  }

  void _onUserStoryChanged() {
    state = state.copyWith(userStory: userStoryController.text);
  }

  void setProject(String? id) {
    state = state.copyWith(selectedProjectId: () => id);
  }

  void setMultiRole(bool value) {
    state = state.copyWith(multiRoleEnabled: value);
  }

  void setUrlFromRecent(String url) {
    urlController.text = url;
  }

  void addTarget() {
    final next = [...state.targets, TargetRow(id: UniqueKey().toString())];
    state = state.copyWith(targets: next);
  }

  void removeTarget(String id) {
    if (state.targets.length <= 1) return;

    final removed = state.targets.firstWhere((t) => t.id == id);
    final next = state.targets.where((t) => t.id != id).toList();

    state = state.copyWith(targets: next);
    removed.dispose();
  }

  /// Creates the run on the server (POST /runs) and returns its id.
  /// Throws [RunFormException] for missing input and ApiException for
  /// server errors.
  Future<String?> submit() async {
    if (!state.canSubmit) return null;

    final story = userStoryController.text.trim();
    final url = _normalizeUrl(urlController.text);
    final targets = state.multiRoleEnabled
        ? [
            for (final t in state.targets)
              if (t.urlController.text.trim().isNotEmpty)
                (
                  url: _normalizeUrl(t.urlController.text),
                  role: t.roleController.text.trim(),
                ),
          ]
        : <({String url, String? role})>[];

    if (state.multiRoleEnabled ? targets.isEmpty : url.isEmpty) {
      throw const RunFormException('Add the URL Nomad should start from.');
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final runId = await ref
          .read(runControlDataSourceProvider)
          .createRun(
            story: story,
            url: url,
            targets: targets,
            projectId: state.selectedProjectId,
          );
      // Dashboard / History reload and show the new run.
      ref.read(runsRevisionProvider.notifier).bump();
      return runId;
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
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
