import 'package:test_agent_mobile/core/run/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/core/run/data/models/runs/run_step_model.dart';

/// Connection state of the live event stream.
enum LiveStatus {
  connecting,
  running,
  pauseRequested,
  cancelRequested,
  paused,
  disconnected,
  error,
}

enum RunAction { pause, resume, cancel }

class RunSessionState {
  final LatestRunModel run;

  /// Steps as raw JSON maps so partial stream updates can be merged.
  final List<Map<String, dynamic>> rawSteps;

  /// Null when not streaming (finished, paused, canceled, or never live).
  final LiveStatus? live;
  final String? streamError;

  /// Control request in flight, if any.
  final RunAction? busy;

  const RunSessionState({
    required this.run,
    required this.rawSteps,
    this.live,
    this.streamError,
    this.busy,
  });

  bool get isLive => live != null;

  List<RunStepModel> get steps => [
    for (final s in rawSteps) RunStepModel.fromJson(s),
  ];

  RunSessionState copyWith({
    LatestRunModel? run,
    List<Map<String, dynamic>>? rawSteps,
    LiveStatus? Function()? live,
    String? Function()? streamError,
    RunAction? Function()? busy,
  }) {
    return RunSessionState(
      run: run ?? this.run,
      rawSteps: rawSteps ?? this.rawSteps,
      live: live != null ? live() : this.live,
      streamError: streamError != null ? streamError() : this.streamError,
      busy: busy != null ? busy() : this.busy,
    );
  }
}
