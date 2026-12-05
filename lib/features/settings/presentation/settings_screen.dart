import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/settings/presentation/widgets/notification_settings_tile.dart';
import 'package:test_agent_mobile/features/settings/presentation/widgets/settings_header.dart';
import 'package:test_agent_mobile/features/settings/presentation/widgets/settings_section.dart';
import 'package:test_agent_mobile/features/settings/presentation/widgets/language_selector.dart';
import 'package:test_agent_mobile/features/settings/presentation/widgets/theme_mode_selector.dart';

/// Settings tab: appearance, language and notifications.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
          children: [
            const SettingsHeader(),
            SizedBox(height: 28.h),
            SettingsSection(
              title: context.tr(LocaleKeys.settings_appearance),
              children: [
                Text(
                  context.tr(LocaleKeys.settings_theme),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context.tr(LocaleKeys.settings_themeSubtitle),
                  style: TextStyle(fontSize: 12.sp, color: c.textMuted),
                ),
                SizedBox(height: 14.h),
                const ThemeModeSelector(),
                SizedBox(height: 22.h),
                Text(
                  context.tr(LocaleKeys.settings_language),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context.tr(LocaleKeys.settings_languageSubtitle),
                  style: TextStyle(fontSize: 12.sp, color: c.textMuted),
                ),
                SizedBox(height: 14.h),
                const LanguageSelector(),
              ],
            ),
            SizedBox(height: 20.h),
            SettingsSection(
              title: context.tr(LocaleKeys.settings_notifications),
              children: const [NotificationSettingsTile()],
            ),
            SizedBox(height: 20.h),
            Center(
              child: Text(
                context.tr(LocaleKeys.settings_moreComing),
                style: TextStyle(fontSize: 12.sp, color: c.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
