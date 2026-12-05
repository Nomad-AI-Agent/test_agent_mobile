import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/refresh_on_reconnect.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/shared/runs/domain/commands/run_commands.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';
import 'package:test_agent_mobile/features/run_details/domain/run_session_state.dart';

/// Loads one run and, while it's active, follows its live event stream.
/// Mirrors the website's useRunStream / useRunDetailPage behaviour.
class RunSessionNotifier extends AsyncNotifier<RunSessionState> {
  RunSessionNotifier(this.runId);

  final String runId;

  StreamSubscription<Map<String, dynamic>>? _sub;
  Timer? _pollTimer;

  /// Retries after the live feed drops while still online.
  static const _retryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
  ];
  int _retries = 0;
  Timer? _retryTimer;

  /// No live event for this long → assume the feed died silently (proxy,
  /// background) and check the run with the server.
  static const silenceLimit = Duration(seconds: 90);
  Timer? _watchdog;

  /// While paused, check now and then in case it was resumed elsewhere
  /// (e.g. from the website).
  static const pausedCheckEvery = Duration(seconds: 15);
  Timer? _pausedTimer;

  /// Debounces reloads triggered by live events this app doesn't know.
  Timer? _unknownEventReload;

  RunSessionState get _s => state.requireValue;

  /// Seen running here, so its finish is news to the other screens (an
  /// already-finished run opened from history isn't).
  bool _wasActive = false;

  /// The question the user last answered (ignored if the stream replays it).
  RunInputRequestModel? _answered;

  /// The server's pending question, unless it's the one just answered.
  RunInputRequestModel? _serverPending(LatestRunModel run) {
    final request = run.inputRequest;
    if (run.waitingForInput != true || request == null) return null;
    if (_answered != null && request.sameQuestionAs(_answered!)) return null;
    return request;
  }

  /// Answers the agent's question (empty [value] = skip it).
  Future<CommandResult<void>> submitInput(String value) async {
    final question = state.value?.pendingInput;
    final result = await ref
        .read(commandRunnerProvider.notifier)
        .run(SubmitRunInputCommand(ref.read(runRepoProvider), runId, value));
    if (!state.hasValue) return result;
    if (result.isSuccess) {
      _answered = question;
      state = AsyncData(_s.copyWith(pendingInput: () => null));
    } else if (result case CommandFailure(
      :final error,
    ) when error is ApiException && error.error.statusCode == 400) {
      // "No input request pending": it was answered elsewhere or timed out.
      state = AsyncData(_s.copyWith(pendingInput: () => null));
      _refetch();
    }
    return result;
  }

  @override
  Future<RunSessionState> build() async {
    ref.onDispose(_dispose);
    // Back online after a drop: reload by itself (live feed or final result).
    refreshOnReconnect(ref, _onBackOnline);
    // Back from the background: the live feed may have died silently.
    final lifecycle = AppLifecycleListener(onResume: _onAppResumed);
    ref.onDispose(lifecycle.dispose);
    final run = await ref.read(runRepoProvider).getRun(runId);
    // Remember it, so if the user goes offline / leaves, they're told when
    // it finishes (see app/finished_runs_watcher.dart).
    if (run.isActive) ref.read(watchedRunsStoreProvider).watch(runId);
    final initial = RunSessionState(
      run: run,
      rawSteps: _stepsOf(run),
      pendingInput: _serverPending(run),
    );
    // Start streaming after the first state is published.
    Future.microtask(_afterUpdate);
    return initial;
  }

  // ── Stream ────────────────────────────────────────────────────────────

  void _openStream() {
    if (_sub != null) return;
    state = AsyncData(
      _s.copyWith(live: () => LiveStatus.connecting, streamError: () => null),
    );
    _sub = ref
        .read(runRepoProvider)
        .runEvents(runId)
        .listen(
          _onEvent,
          onError: (Object e) => _onStreamLost(),
          onDone: () {
            _closeStream(null);
            _refetch();
          },
          cancelOnError: true,
        );
    _kickWatchdog();
  }

  void _closeStream(LiveStatus? finalStatus) {
    _watchdog?.cancel();
    _sub?.cancel();
    _sub = null;
    if (state.hasValue) {
      state = AsyncData(_s.copyWith(live: () => finalStatus));
    }
  }

  /// The live feed broke. Offline: wait for the connection (the run keeps
  /// going on the server). Online: retry a few times, then give up.
  Future<void> _onStreamLost() async {
    _closeStream(LiveStatus.reconnecting);
    final online = await ref.read(connectivityServiceProvider).isConnected;
    if (!state.hasValue) return;
    if (!online) {
      _closeStream(LiveStatus.offline);
      return; // _onBackOnline takes over
    }
    if (_retries >= _retryDelays.length) {
      _closeStream(LiveStatus.disconnected); // manual Reconnect from here
      return;
    }
    _retryTimer?.cancel();
    _retryTimer = Timer(_retryDelays[_retries++], _recover);
  }

  /// Asks the server where the run is (which reopens the live feed if it's
  /// still going). If that fails too, counts as another lost attempt: the
  /// retries go on, and end on "disconnected" with a Reconnect button,
  /// rather than staying on "reconnecting" forever.
  Future<void> _recover() async {
    if (!await _refetch() && state.hasValue && _sub == null) {
      await _onStreamLost();
    }
  }

  void _onBackOnline() {
    _retries = 0;
    _retryTimer?.cancel();
    if (!state.hasValue) {
      ref.invalidateSelf(); // first load failed while offline: try again
      return;
    }
    _recover();
  }

  /// Back in the foreground: reload, and restart the live feed if the run is
  /// still going (Android often closes it without an error in background).
  void _onAppResumed() {
    if (!state.hasValue) {
      ref.invalidateSelf();
      return;
    }
    _retries = 0;
    if (_sub != null) _closeStream(LiveStatus.reconnecting);
    _recover(); // reopens the feed if still active
  }

  /// Restarts the silence countdown (on every event, and when the feed opens).
  void _kickWatchdog() {
    _watchdog?.cancel();
    _watchdog = Timer(silenceLimit, () {
      if (_sub == null || !state.hasValue) return;
      _closeStream(LiveStatus.reconnecting);
      _recover(); // reopens the feed if the run is still going
    });
  }

  /// An event type this app doesn't know (e.g. added to the backend later):
  /// don't drop it silently, reload the run so the screen stays correct.
  void _onUnknownEvent() {
    _unknownEventReload?.cancel();
    _unknownEventReload = Timer(const Duration(seconds: 1), _refetch);
  }

  /// Applies one live event. An event whose fields aren't what the app
  /// expects (wrong type, missing piece) is not dropped: the run is
  /// reloaded from the server instead, so the screen stays right.
  void _onEvent(Map<String, dynamic> data) {
    try {
      _applyEvent(data);
    } on Object catch (e) {
      assert(() {
        debugPrint('Run $runId: unreadable live event (${data['type']}): $e');
        return true;
      }());
      _onUnknownEvent();
    }
  }

  void _applyEvent(Map<String, dynamic> data) {
    if (!state.hasValue) return;
    _retries = 0; // the feed works again
    _kickWatchdog();
    final run = _s.run;
    switch (data['type']) {
      case 'step':
        _answered = null; // the agent moved on
        // The agent finishes the step it's on before pausing / stopping: a
        // step arriving then mustn't make a pending pause or stop look undone.
        final pausing = run.effectiveStatus == RunStatus.pauseRequested;
        final live = _s.live;
        state = AsyncData(
          _s.copyWith(
            rawSteps: _mergeStep(_s.rawSteps, data),
            live: () =>
                live == LiveStatus.pauseRequested ||
                    live == LiveStatus.cancelRequested
                ? live
                : LiveStatus.running,
            run: pausing
                ? run
                : run.copyWith(overallStatus: RunStatus.running.wire),
            pendingInput: () => null,
          ),
        );
      case 'input_request':
        final request = RunInputRequestModel.fromJson(data);
        // The stream replays past events on reconnect: don't ask again for
        // something the user just answered.
        if (_answered != null && request.sameQuestionAs(_answered!)) break;
        state = AsyncData(
          _s.copyWith(
            pendingInput: () => request,
            live: () => LiveStatus.running,
          ),
        );
      case 'cancel_requested':
        state = AsyncData(
          _s.copyWith(
            live: () => LiveStatus.cancelRequested,
            run: run.copyWith(
              canceled: true,
              cancelReason: data['reason'] as String? ?? run.cancelReason,
            ),
          ),
        );
      case 'pause_requested':
        state = AsyncData(
          _s.copyWith(
            live: () => LiveStatus.pauseRequested,
            run: run.copyWith(overallStatus: RunStatus.pauseRequested.wire),
          ),
        );
      case 'paused':
        state = AsyncData(
          _s.copyWith(
            run: run.copyWith(
              paused: true,
              overallStatus: RunStatus.paused.wire,
            ),
          ),
        );
        _closeStream(null);
        _refetch();
      case 'resumed':
        state = AsyncData(
          _s.copyWith(
            live: () => LiveStatus.running,
            run: run.copyWith(
              paused: false,
              overallStatus: RunStatus.running.wire,
            ),
          ),
        );
      case 'finished':
        state = AsyncData(
          _s.copyWith(
            run: run.copyWith(
              overallStatus:
                  data['overall_status'] as String? ?? run.overallStatus,
              summary: data['summary'] as String? ?? run.summary,
              passed: (data['passed'] as num?)?.toInt() ?? run.passed,
              failed: (data['failed'] as num?)?.toInt() ?? run.failed,
              totalDurationMs:
                  (data['total_duration_ms'] as num?)?.toInt() ??
                  run.totalDurationMs,
            ),
          ),
        );
        _closeStream(null);
        _refetch();
      case 'error':
        state = AsyncData(
          _s.copyWith(
            streamError: () =>
                data['message']?.toString() ??
                LocaleKeys.runDetails_banner_connectionFailed.tr(),
          ),
        );
        _closeStream(LiveStatus.error);
        _refetch();
      case 'done':
        _closeStream(null);
        _refetch();
      default:
        _onUnknownEvent();
    }
  }

  /// Steps are keyed by `step_index ?? index`; an update for an existing
  /// step is merged into it (start + finish of the same step).
  static List<Map<String, dynamic>> _mergeStep(
    List<Map<String, dynamic>> steps,
    Map<String, dynamic> incoming,
  ) {
    final step = Map<String, dynamic>.of(incoming)..remove('type');
    final order = step['step_index'] ?? step['index'];
    final next = [...steps];
    if (order != null) {
      final i = next.indexWhere(
        (s) => (s['step_index'] ?? s['index']) == order,
      );
      if (i != -1) {
        next[i] = {...next[i], ...step};
        return next;
      }
    }
    next.add(step);
    return next;
  }

  static List<Map<String, dynamic>> _stepsOf(LatestRunModel run) => [
    for (final s in run.steps ?? const []) s.toJson(),
  ];

  // ── Refetch, polling and lifecycle ────────────────────────────────────

  /// Reloads the run from the server. False when that failed (the screen
  /// keeps what it has).
  Future<bool> _refetch() async {
    try {
      final fresh = await ref.read(runRepoProvider).getRun(runId);
      if (!state.hasValue) return true; // nothing on screen to update
      final serverSteps = _stepsOf(fresh);
      state = AsyncData(
        _s.copyWith(
          run: fresh,
          // Keep live steps if the server record doesn't carry them yet.
          rawSteps: serverSteps.isNotEmpty ? serverSteps : _s.rawSteps,
          pendingInput: () => _serverPending(fresh),
        ),
      );
      _afterUpdate();
      return true;
    } catch (_) {
      return false; // keep what we have
    }
  }

  /// Open the stream / poll when the run state calls for it.
  void _afterUpdate() {
    if (!state.hasValue) return;
    final run = _s.run;
    // Paused, stopped or finished: the agent no longer waits for an answer.
    if (!run.isActive && _s.pendingInput != null) {
      state = AsyncData(_s.copyWith(pendingInput: () => null));
    }
    // The user is looking at the result: no "finished" notification needed.
    if (run.effectiveStatus.isFinished) {
      ref.read(watchedRunsStoreProvider).unwatch(runId);
      // Dashboard, history and projects pick up the result.
      if (_wasActive) {
        ref.read(runsRevisionProvider.notifier).runFinished(runId);
      }
    }
    if (run.isActive) _wasActive = true;
    // No longer running and no feed open: a "reconnecting" / "offline"
    // banner is out of date, and would hide the finished report.
    if (!run.shouldStream && _sub == null && _s.live != null) {
      state = AsyncData(_s.copyWith(live: () => null));
    }
    if (run.shouldStream && _sub == null) _openStream();

    // Paused (may be resumed elsewhere) or a status this app doesn't know
    // yet (don't assume it's over): check with the server now and then.
    final status = run.effectiveStatus;
    final paused = status == RunStatus.paused || status == RunStatus.unknown;
    if (paused && _pausedTimer == null) {
      _pausedTimer = Timer.periodic(pausedCheckEvery, (_) => _refetch());
    } else if (!paused) {
      _pausedTimer?.cancel();
      _pausedTimer = null;
    }

    final wantsPoll = run.needsPolling;
    if (wantsPoll && _pollTimer == null) {
      _pollTimer = Timer.periodic(
        const Duration(milliseconds: 1500),
        (_) => _refetch(),
      );
    } else if (!wantsPoll) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  /// Pull-to-refresh. False when the server couldn't be reached.
  Future<bool> refresh() => _refetch();

  /// Reload the run and reopen the live feed if it's still running.
  /// A failed attempt goes through the usual retries again.
  Future<void> reconnect() {
    _retries = 0;
    return _recover();
  }

  void _dispose() {
    _pollTimer?.cancel();
    _retryTimer?.cancel();
    _watchdog?.cancel();
    _pausedTimer?.cancel();
    _unknownEventReload?.cancel();
    _sub?.cancel();
  }

  // ── Controls ──────────────────────────────────────────────────────────

  Future<CommandResult<void>> pause() => _control(
    RunAction.pause,
    optimistic: (r) => r.copyWith(overallStatus: RunStatus.pauseRequested.wire),
    command: PauseRunCommand(ref.read(runRepoProvider), runId),
  );

  Future<CommandResult<void>> resume() => _control(
    RunAction.resume,
    optimistic: (r) =>
        r.copyWith(paused: false, overallStatus: RunStatus.resuming.wire),
    command: ResumeRunCommand(ref.read(runRepoProvider), runId),
  );

  Future<CommandResult<void>> cancel() => _control(
    RunAction.cancel,
    optimistic: (r) => r.copyWith(canceled: true),
    command: CancelRunCommand(ref.read(runRepoProvider), runId),
  );

  /// Shows the change immediately (optimistic), runs [command] through the
  /// shared runner, and rolls the change back if it fails.
  Future<CommandResult<void>> _control(
    RunAction action, {
    required LatestRunModel Function(LatestRunModel) optimistic,
    required AppCommand<void> command,
  }) async {
    if (!state.hasValue ||
        _s.busy != null ||
        !_applies(action, _s.run.effectiveStatus)) {
      // E.g. Stop confirmed after the run already finished: nothing to do.
      return CommandSkipped(command);
    }
    final before = _s.run;
    state = AsyncData(_s.copyWith(busy: () => action, run: optimistic(before)));

    final result = await ref.read(commandRunnerProvider.notifier).run(command);

    if (result.isSuccess) {
      state = AsyncData(_s.copyWith(busy: () => null));
      if (action == RunAction.cancel) _closeStream(null);
      await _refetch();
      _afterUpdate();
    } else {
      state = AsyncData(_s.copyWith(busy: () => null, run: before));
    }
    return result;
  }

  /// Whether [action] still makes sense for a run in [status] (the run may
  /// have moved on while a dialog was open).
  static bool _applies(RunAction action, RunStatus status) => switch (action) {
    // A run that hasn't started yet has nothing to pause.
    RunAction.pause =>
      status.isActive &&
          status != RunStatus.pending &&
          status != RunStatus.pauseRequested,
    RunAction.resume => status == RunStatus.paused,
    RunAction.cancel => status.isActive || status == RunStatus.paused,
  };
}

final runSessionProvider = AsyncNotifierProvider.autoDispose
    .family<RunSessionNotifier, RunSessionState, String>(
      RunSessionNotifier.new,
    );
