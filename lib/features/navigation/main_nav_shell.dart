import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/navigation/nav_index_provider.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/dashboard_screen.dart';
import 'package:test_agent_mobile/features/history/presentation/history_screen.dart';
import 'package:test_agent_mobile/features/navigation/widgets/app_nav_bar.dart';
import 'package:test_agent_mobile/features/projects/presentation/projects_screen.dart';
import 'package:test_agent_mobile/features/run/presentation/run_screen.dart';
import 'package:test_agent_mobile/features/settings/presentation/settings_screen.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class MainNavShell extends ConsumerStatefulWidget {
  const MainNavShell({super.key});

  @override
  ConsumerState<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends ConsumerState<MainNavShell> {
  final List<Widget> _screens = const [
    DashboardScreen(),
    RunScreen(),
    HistoryScreen(),
    ProjectsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(navIndexProvider);
    final mediaQuery = MediaQuery.of(context);
    final navBarHeight = AppNavBar.totalHeight(context);
    // The keyboard overlaps the nav bar first, so the tab screens above it
    // only need to make room for the part of the keyboard that reaches them.
    final contentBottomInset = math.max(
      0.0,
      mediaQuery.viewInsets.bottom - navBarHeight,
    );

    return Scaffold(
      backgroundColor: context.colors.surface,
      // Keep the nav bar pinned to the bottom when the keyboard opens instead
      // of letting the Scaffold push it up above the keyboard.
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          Expanded(
            child: MediaQuery(
              data: mediaQuery.copyWith(
                viewInsets: mediaQuery.viewInsets.copyWith(
                  bottom: contentBottomInset,
                ),
              ),
              child: IndexedStack(index: currentIndex, children: _screens),
            ),
          ),
          AppNavBar(
            currentIndex: currentIndex,
            onTap: ref.read(navIndexProvider.notifier).select,
          ),
        ],
      ),
    );
  }
}
