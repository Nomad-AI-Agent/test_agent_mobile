import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';

/// Tab indexes of MainNavShell (must match the order of its screens).
abstract final class NavTab {
  static const dashboard = 0;
  static const run = 1;
  static const history = 2;
  static const projects = 3;
  static const settings = 4;
}

/// Selected bottom-nav tab. Lets other screens switch tabs, e.g. project
/// details → "New run" opens the Run tab.
class NavIndexNotifier extends Notifier<int> {
  @override
  int build() {
    ref.watch(sessionEpochProvider); // a new user starts on the dashboard
    return NavTab.dashboard;
  }

  void select(int index) => state = index;
}

final navIndexProvider = NotifierProvider<NavIndexNotifier, int>(
  NavIndexNotifier.new,
);
