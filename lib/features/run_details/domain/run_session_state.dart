import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_step_model.dart';

/// Connection state of the live event stream.
enum LiveStatus {
  connecting,

  /// The device is offline; the run keeps going on the server. Reloads by
  /// itself when the connection is back.
  offline,

  /// The live feed dropped while online; retrying shortly.
  reconnecting,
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

  /// The agent is waiting for the user to answer this.
  final RunInputRequestModel? pendingInput;

  const RunSessionState({
    required this.run,
    required this.rawSteps,
    this.live,
    this.streamError,
    this.busy,
    this.pendingInput,
  });

  bool get isLive => live != null;

  /// Parsed steps, computed once per state (the stream creates a new state
  /// for every event, and the UI reads this several times per build).
  List<RunStepModel> get steps => _parsedSteps[this] ??= [
    for (final s in rawSteps) RunStepModel.fromJson(s),
  ];

  static final _parsedSteps = Expando<List<RunStepModel>>('steps');

  RunSessionState copyWith({
    LatestRunModel? run,
    List<Map<String, dynamic>>? rawSteps,
    LiveStatus? Function()? live,
    String? Function()? streamError,
    RunAction? Function()? busy,
    RunInputRequestModel? Function()? pendingInput,
  }) {
    return RunSessionState(
      run: run ?? this.run,
      rawSteps: rawSteps ?? this.rawSteps,
      live: live != null ? live() : this.live,
      streamError: streamError != null ? streamError() : this.streamError,
      busy: busy != null ? busy() : this.busy,
      pendingInput: pendingInput != null ? pendingInput() : this.pendingInput,
    );
  }
}
