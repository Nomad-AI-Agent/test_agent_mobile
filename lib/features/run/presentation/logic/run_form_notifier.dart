// lib/features/run/presentation/providers/run_form_notifier.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/run/data/recent_urls_store.dart';
import 'package:test_agent_mobile/features/run/data/run_draft_store.dart';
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
    // A selected project deleted elsewhere (website, another device) must
    // not stay selected: the run would be sent to a project that's gone.
    ref.listen(projectsListProvider, (_, next) {
      final projects = next.value?.projects;
      final id = state.selectedProjectId;
      if (projects != null && id != null && !projects.any((p) => p.id == id)) {
        setProject(null);
      }
    });
    return _fromDraft(ref.read(runDraftStoreProvider).read());
  }

  static TargetRow _newTarget() => TargetRow(id: UniqueKey().toString());

  /// The form as the user left it (or empty).
  static RunFormState _fromDraft(RunDraft? draft) {
    if (draft == null) return RunFormState(targets: [_newTarget()]);
    return RunFormState(
      selectedProjectId: draft.projectId,
      multiRoleEnabled: draft.multiRole,
      url: draft.url,
      userStory: draft.story,
      targets: draft.targets.isEmpty
          ? [_newTarget()]
          : [
              for (final t in draft.targets)
                _newTarget().copyWith(url: t.url, role: t.role),
            ],
    );
  }

  /// Keeps what was typed so far on the device (see [RunDraftStore]).
  void _saveDraft() => ref.read(runDraftStoreProvider).save((
    projectId: state.selectedProjectId,
    multiRole: state.multiRoleEnabled,
    url: state.url,
    story: state.userStory,
    targets: [for (final t in state.targets) (url: t.url, role: t.role)],
  ));

  void setProject(String? id) {
    state = state.copyWith(selectedProjectId: () => id);
    _saveDraft();
  }

  void setMultiRole(bool value) {
    state = state.copyWith(
      multiRoleEnabled: value,
      urlError: () => null,
      targetErrors: const {},
    );
    _saveDraft();
  }

  void setUrl(String url) {
    if (url == state.url) return;
    state = state.copyWith(url: url, urlError: () => null);
    _saveDraft();
  }

  void setStory(String story) {
    if (story == state.userStory) return;
    state = state.copyWith(userStory: story);
    _saveDraft();
  }

  void updateTarget(String id, {String? url, String? role}) {
    state = state.copyWith(
      targets: [
        for (final t in state.targets)
          t.id == id ? t.copyWith(url: url, role: role) : t,
      ],
      // Editing a target clears its error.
      targetErrors: {...state.targetErrors}..remove(id),
    );
    _saveDraft();
  }

  void addTarget() {
    state = state.copyWith(targets: [...state.targets, _newTarget()]);
    _saveDraft();
  }

  void removeTarget(String id) {
    if (state.targets.length <= 1) return;
    state = state.copyWith(
      targets: state.targets.where((t) => t.id != id).toList(),
      targetErrors: {...state.targetErrors}..remove(id),
    );
    _saveDraft();
  }

  /// Checks the input, then runs [StartRunCommand] and returns its result.
  ///
  /// Null when nothing was sent: the story is missing, or a URL is missing
  /// or invalid (then [RunFormState.urlError] / [RunFormState.targetErrors]
  /// say what to fix, shown at the fields).
  Future<CommandResult<String>?> submit() async {
    if (!state.canSubmit || !_validate()) return null;

    final story = state.userStory.trim();
    final url = _normalizeUrl(state.url);
    final targets = state.multiRoleEnabled
        ? [
            for (final t in state.targets)
              if (t.url.trim().isNotEmpty)
                (url: _normalizeUrl(t.url), role: t.role.trim()),
          ]
        : <({String url, String? role})>[];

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
      if (result case CommandSuccess(value: final runId)) {
        // Dashboard / History reload and show the new run.
        ref.read(runsRevisionProvider.notifier).bump();
        // Tell the user when it finishes, even if they go offline meanwhile.
        ref.read(watchedRunsStoreProvider).watch(runId);
        ref
            .read(recentUrlsProvider.notifier)
            .remember(
              state.multiRoleEnabled ? [for (final t in targets) t.url] : [url],
            )
            .ignore();
      }
      return result;
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }

  /// Empties the form after a run was launched, so coming back to it (and
  /// tapping Launch) can't start the same run again by accident. The project
  /// and the single / multi-role choice are kept.
  void clearAfterLaunch() {
    state = state.copyWith(
      url: '',
      userStory: '',
      targets: [_newTarget()],
      urlError: () => null,
      targetErrors: const {},
    );
    _saveDraft(); // nothing left to keep: forgets the draft
  }

  /// Puts what's wrong with the URL(s) into the state. True when all good.
  bool _validate() {
    if (!state.multiRoleEnabled) {
      final url = _normalizeUrl(state.url);
      final error = url.isEmpty
          ? LocaleKeys.run_errors_urlMissing
          : _urlProblem(url);
      state = state.copyWith(urlError: () => error);
      return error == null;
    }

    final errors = <String, String>{};
    for (final t in state.targets) {
      final url = _normalizeUrl(t.url);
      if (url.isEmpty) {
        // A role without a URL was meant to be tested: don't drop it.
        if (t.role.trim().isNotEmpty) {
          errors[t.id] = LocaleKeys.run_errors_targetUrlMissing;
        }
      } else if (_urlProblem(url) case final problem?) {
        errors[t.id] = problem;
      }
    }
    if (!state.hasUrl) {
      errors[state.targets.first.id] = LocaleKeys.run_errors_targetUrlMissing;
    }
    state = state.copyWith(targetErrors: errors);
    return errors.isEmpty;
  }

  /// What's wrong with a typed [url] (translation key), or null.
  static String? _urlProblem(String url) {
    if (!isValidWebUrl(url)) return LocaleKeys.run_errors_urlInvalid;
    if (!isPublicUrl(url)) return LocaleKeys.run_errors_urlNotPublic;
    return null;
  }

  /// Whether the agent, which runs on Nomad's servers, can reach [url]:
  /// not this device (`localhost`), a local-network name (`.local`), or a
  /// private / loopback / link-local IPv4 address.
  static bool isPublicUrl(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host == 'localhost' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local') ||
        host.endsWith('.internal')) {
      return false;
    }
    final ip = RegExp(
      r'^(\d{1,3})\.(\d{1,3})\.\d{1,3}\.\d{1,3}$',
    ).firstMatch(host);
    if (ip == null) return true; // a domain name
    final a = int.parse(ip[1]!);
    final b = int.parse(ip[2]!);
    return !(a == 0 ||
        a == 10 ||
        a == 127 ||
        (a == 100 && b >= 64 && b <= 127) || // carrier-grade NAT
        (a == 169 && b == 254) ||
        (a == 172 && b >= 16 && b <= 31) ||
        (a == 192 && b == 168));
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
