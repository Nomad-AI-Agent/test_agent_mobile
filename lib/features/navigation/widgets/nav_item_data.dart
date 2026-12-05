import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';

class NavItemData {
  final IconData icon;
  final IconData activeIcon;

  /// Translation key of the tab's label.
  final String labelKey;

  /// Shows the pulsing "agent ready" dot when this tab isn't selected.
  final bool showLiveDot;

  const NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.labelKey,
    this.showLiveDot = false,
  });
}

/// Order must match the screens in MainNavShell.
const List<NavItemData> navItems = [
  NavItemData(
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard_rounded,
    labelKey: LocaleKeys.nav_dashboard,
  ),
  NavItemData(
    icon: Icons.play_circle_outline_rounded,
    activeIcon: Icons.play_circle_rounded,
    labelKey: LocaleKeys.nav_run,
    showLiveDot: true,
  ),
  NavItemData(
    icon: Icons.folder_outlined,
    activeIcon: Icons.folder_rounded,
    labelKey: LocaleKeys.nav_projects,
  ),
  NavItemData(
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings_rounded,
    labelKey: LocaleKeys.nav_settings,
  ),
];
