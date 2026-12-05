import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bumped when the runs change: a run was started, or one finished. Screens
/// showing runs or run stats (dashboard, history, projects) watch it to
/// reload, so features don't need to know about each other.
class RunsRevisionNotifier extends Notifier<int> {
  /// Runs already reported as finished. The same finish can be noticed by
  /// the live run screen, the background checker and a push; reload once.
  final _finished = <String>{};

  @override
  int build() => 0;

  void bump() => state++;

  /// [runId] finished: reload, unless this run was already reported.
  void runFinished(String runId) {
    if (_finished.add(runId)) bump();
  }
}

final runsRevisionProvider = NotifierProvider<RunsRevisionNotifier, int>(
  RunsRevisionNotifier.new,
);
