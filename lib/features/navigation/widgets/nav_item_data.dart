import 'package:material_ui/material_ui.dart';

class NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// Shows the pulsing "agent ready" dot when this tab isn't selected.
  final bool showLiveDot;

  const NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.showLiveDot = false,
  });
}

/// Order must match the screens in MainNavShell.
const List<NavItemData> navItems = [
  NavItemData(
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard_rounded,
    label: 'Dashboard',
  ),
  NavItemData(
    icon: Icons.play_circle_outline_rounded,
    activeIcon: Icons.play_circle_rounded,
    label: 'Run',
    showLiveDot: true,
  ),
  NavItemData(
    icon: Icons.history_rounded,
    activeIcon: Icons.history_rounded,
    label: 'History',
  ),
  NavItemData(
    icon: Icons.folder_outlined,
    activeIcon: Icons.folder_rounded,
    label: 'Projects',
  ),
  NavItemData(
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings_rounded,
    label: 'Settings',
  ),
];
