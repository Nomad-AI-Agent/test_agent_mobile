import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/refresh_on_reconnect.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/shared/runs/domain/commands/run_commands.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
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

  RunSessionState get _s => state.requireValue;

  @override
  Future<RunSessionState> build() async {
    ref.onDispose(_dispose);
    // Back online after a drop: reload by itself (live feed or final result).
    refreshOnReconnect(ref, _onBackOnline);
    final run = await ref.read(runRepoProvider).getRun(runId);
    // Remember it, so if the user goes offline / leaves, they're told when
    // it finishes (see app/finished_runs_watcher.dart).
    if (run.isActive) ref.read(watchedRunsStoreProvider).watch(runId);
    final initial = RunSessionState(run: run, rawSteps: _stepsOf(run));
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
  }

  void _closeStream(LiveStatus? finalStatus) {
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
    _retryTimer = Timer(_retryDelays[_retries++], _refetch);
  }

  void _onBackOnline() {
    _retries = 0;
    _retryTimer?.cancel();
    if (!state.hasValue) {
      ref.invalidateSelf(); // first load failed while offline: try again
      return;
    }
    _refetch();
  }

  void _onEvent(Map<String, dynamic> data) {
    if (!state.hasValue) return;
    _retries = 0; // the feed works again
    final run = _s.run;
    switch (data['type']) {
      case 'step':
        state = AsyncData(
          _s.copyWith(
            rawSteps: _mergeStep(_s.rawSteps, data),
            live: () => LiveStatus.running,
            run: run.copyWith(overallStatus: RunStatus.running.wire),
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
                data['message']?.toString() ?? 'The live connection failed.',
          ),
        );
        _closeStream(LiveStatus.error);
        _refetch();
      case 'done':
        _closeStream(null);
        _refetch();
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

  Future<void> _refetch() async {
    try {
      final fresh = await ref.read(runRepoProvider).getRun(runId);
      if (!state.hasValue) return;
      final serverSteps = _stepsOf(fresh);
      state = AsyncData(
        _s.copyWith(
          run: fresh,
          // Keep live steps if the server record doesn't carry them yet.
          rawSteps: serverSteps.isNotEmpty ? serverSteps : _s.rawSteps,
        ),
      );
      _afterUpdate();
    } catch (_) {
      // Keep what we have; pull-to-refresh can retry.
    }
  }

  /// Open the stream / poll when the run state calls for it.
  void _afterUpdate() {
    if (!state.hasValue) return;
    final run = _s.run;
    // The user is looking at the result: no "finished" notification needed.
    if (run.effectiveStatus.isFinished) {
      ref.read(watchedRunsStoreProvider).unwatch(runId);
    }
    if (run.shouldStream && _sub == null) _openStream();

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

  Future<void> refresh() => _refetch();

  /// Reload the run and reopen the live feed if it's still running.
  Future<void> reconnect() {
    _retries = 0;
    return _refetch();
  }

  void _dispose() {
    _pollTimer?.cancel();
    _retryTimer?.cancel();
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
    if (!state.hasValue || _s.busy != null) return CommandSkipped(command);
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
}

final runSessionProvider = AsyncNotifierProvider.autoDispose
    .family<RunSessionNotifier, RunSessionState, String>(
      RunSessionNotifier.new,
    );
