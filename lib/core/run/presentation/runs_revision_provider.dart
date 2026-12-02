import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bumped when the list of runs changes (e.g. a run was started). Run lists
/// watch it to reload, so features don't need to know about each other.
class RunsRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final runsRevisionProvider = NotifierProvider<RunsRevisionNotifier, int>(
  RunsRevisionNotifier.new,
);
