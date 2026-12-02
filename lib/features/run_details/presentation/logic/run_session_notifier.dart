import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/run/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/core/run/domain/run_status_rules.dart';
import 'package:test_agent_mobile/core/run/presentation/run_provider.dart';
import 'package:test_agent_mobile/features/run_details/domain/run_session_state.dart';

/// Loads one run and, while it's active, follows its live event stream.
/// Mirrors the website's useRunStream / useRunDetailPage behaviour.
class RunSessionNotifier extends AsyncNotifier<RunSessionState> {
  RunSessionNotifier(this.runId);

  final String runId;

  CancelToken? _streamToken;
  StreamSubscription<Map<String, dynamic>>? _sub;
  Timer? _pollTimer;

  RunSessionState get _s => state.requireValue;

  @override
  Future<RunSessionState> build() async {
    ref.onDispose(_dispose);
    final run = await ref.read(runControlDataSourceProvider).getRun(runId);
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
    final token = _streamToken = CancelToken();
    _sub = ref
        .read(runStreamDataSourceProvider)
        .connect(runId, cancelToken: token)
        .listen(
          _onEvent,
          onError: (Object e) {
            if (token.isCancelled) return;
            _closeStream(LiveStatus.disconnected);
            _refetch();
          },
          onDone: () {
            if (token.isCancelled) return;
            _closeStream(null);
            _refetch();
          },
          cancelOnError: true,
        );
  }

  void _closeStream(LiveStatus? finalStatus) {
    _streamToken?.cancel();
    _streamToken = null;
    _sub?.cancel();
    _sub = null;
    if (state.hasValue) {
      state = AsyncData(_s.copyWith(live: () => finalStatus));
    }
  }

  void _onEvent(Map<String, dynamic> data) {
    if (!state.hasValue) return;
    final run = _s.run;
    switch (data['type']) {
      case 'step':
        state = AsyncData(
          _s.copyWith(
            rawSteps: _mergeStep(_s.rawSteps, data),
            live: () => LiveStatus.running,
            run: run.copyWith(overallStatus: 'running'),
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
            run: run.copyWith(overallStatus: 'pause_requested'),
          ),
        );
      case 'paused':
        state = AsyncData(
          _s.copyWith(run: run.copyWith(paused: true, overallStatus: 'paused')),
        );
        _closeStream(null);
        _refetch();
      case 'resumed':
        state = AsyncData(
          _s.copyWith(
            live: () => LiveStatus.running,
            run: run.copyWith(paused: false, overallStatus: 'running'),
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
      final fresh = await ref.read(runControlDataSourceProvider).getRun(runId);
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
    if (RunStatusRules.shouldStream(run) && _sub == null) _openStream();

    final wantsPoll = RunStatusRules.needsPolling(run);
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
  Future<void> reconnect() => _refetch();

  void _dispose() {
    _pollTimer?.cancel();
    _streamToken?.cancel();
    _sub?.cancel();
  }

  // ── Controls ──────────────────────────────────────────────────────────

  Future<void> pause() => _control(
    RunAction.pause,
    optimistic: (r) => r.copyWith(overallStatus: 'pause_requested'),
    call: () => ref.read(runControlDataSourceProvider).pause(runId),
  );

  Future<void> resume() => _control(
    RunAction.resume,
    optimistic: (r) => r.copyWith(paused: false, overallStatus: 'resuming'),
    call: () => ref.read(runControlDataSourceProvider).resume(runId),
  );

  Future<void> cancel() => _control(
    RunAction.cancel,
    optimistic: (r) => r.copyWith(canceled: true),
    call: () => ref.read(runControlDataSourceProvider).cancel(runId),
  );

  Future<void> _control(
    RunAction action, {
    required LatestRunModel Function(LatestRunModel) optimistic,
    required Future<void> Function() call,
  }) async {
    if (!state.hasValue || _s.busy != null) return;
    final before = _s.run;
    state = AsyncData(_s.copyWith(busy: () => action, run: optimistic(before)));
    try {
      await call();
      state = AsyncData(_s.copyWith(busy: () => null));
      if (action == RunAction.cancel) _closeStream(null);
      await _refetch();
      _afterUpdate();
    } catch (_) {
      state = AsyncData(_s.copyWith(busy: () => null, run: before));
      rethrow;
    }
  }
}

final runSessionProvider = AsyncNotifierProvider.autoDispose
    .family<RunSessionNotifier, RunSessionState, String>(
      RunSessionNotifier.new,
    );
