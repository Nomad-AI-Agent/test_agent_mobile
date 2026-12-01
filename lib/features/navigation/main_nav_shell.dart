import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/dashboard_screen.dart';
import 'package:test_agent_mobile/features/history/presentation/history_screen.dart';
import 'package:test_agent_mobile/features/navigation/navigation_screen.dart';
import 'package:test_agent_mobile/features/projects/presentation/projects_screen.dart';
import 'package:test_agent_mobile/features/run/presentation/run_screen.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class MainNavShell extends StatefulWidget {
  const MainNavShell({super.key});

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    RunScreen(),
    HistoryScreen(),
    ProjectsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    // Total height the nav bar occupies (bar + vertical margins). Keep in sync
    // with NavigationScreen.
    final navBarHeight = 64.h + 30.h;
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
              child: IndexedStack(index: _currentIndex, children: _screens),
            ),
          ),
          NavigationScreen(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ],
      ),
    );
  }
}
