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
  String get failureMessage => "Couldn't start the run.";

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
  String get failureMessage => "Couldn't pause the run.";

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
  String get failureMessage => "Couldn't resume the run.";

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
  String get failureMessage => "Couldn't stop the run.";

  @override
  Future<void> execute() => _repo.cancelRun(runId);
}
