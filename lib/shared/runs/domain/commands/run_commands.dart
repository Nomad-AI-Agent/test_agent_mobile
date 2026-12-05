import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';

/// Starts a test run; the result is the new run's id.
class StartRunCommand extends AppCommand<String> {
  const StartRunCommand(
    this._repo, {
    required this.story,
    this.url,
    this.targets = const [],
    this.projectId,
  });

  final RunRepo _repo;
  final String story;
  final String? url;
  final List<({String url, String? role})> targets;
  final String? projectId;

  @override
  String get key => 'start_run';

  @override
  String get failureMessage => LocaleKeys.shared_runs_startFailed.tr();

  @override
  Future<String> execute() => _repo.createRun(
    story: story,
    url: url,
    targets: targets,
    projectId: projectId,
  );
}

class PauseRunCommand extends AppCommand<void> {
  const PauseRunCommand(this._repo, this.runId);

  final RunRepo _repo;
  final String runId;

  @override
  String get key => 'pause_run:$runId';

  @override
  String get failureMessage => LocaleKeys.shared_runs_pauseFailed.tr();

  @override
  Future<void> execute() => _repo.pauseRun(runId);
}

class ResumeRunCommand extends AppCommand<void> {
  const ResumeRunCommand(this._repo, this.runId);

  final RunRepo _repo;
  final String runId;

  @override
  String get key => 'resume_run:$runId';

  @override
  String get failureMessage => LocaleKeys.shared_runs_resumeFailed.tr();

  @override
  Future<void> execute() => _repo.resumeRun(runId);
}

class CancelRunCommand extends AppCommand<void> {
  const CancelRunCommand(this._repo, this.runId);

  final RunRepo _repo;
  final String runId;

  @override
  String get key => 'cancel_run:$runId';

  @override
  String get failureMessage => LocaleKeys.shared_runs_stopFailed.tr();

  @override
  Future<void> execute() => _repo.cancelRun(runId);
}

/// Answers the agent's question during a run (credentials, OTP, …).
/// An empty [value] means "skip": the agent carries on without it.
class SubmitRunInputCommand extends AppCommand<void> {
  const SubmitRunInputCommand(this._repo, this.runId, this.value);

  final RunRepo _repo;
  final String runId;

  /// Never logged (the runner only logs [key]); may be a password.
  final String value;

  @override
  String get key => 'run_input:$runId';

  @override
  String get failureMessage => LocaleKeys.shared_runs_inputFailed.tr();

  @override
  Future<void> execute() => _repo.submitRunInput(runId, value);
}
