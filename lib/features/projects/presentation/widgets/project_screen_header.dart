import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/search/search_toggle_button.dart';

class ProjectsScreenHeader extends StatelessWidget {
  final bool isSearchOpen;
  final VoidCallback onToggleSearch;

  const ProjectsScreenHeader({
    super.key,
    required this.isSearchOpen,
    required this.onToggleSearch,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(LocaleKeys.projects_eyebrow),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                  color: c.textMuted,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                context.tr(LocaleKeys.projects_title),
                style: TextStyle(
                  fontFamily: 'Newsreader',
                  fontSize: 30.sp,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: c.onSurface,
                ),
              ),
            ],
          ),
        ),
        SearchToggleButton(isOpen: isSearchOpen, onPressed: onToggleSearch),
      ],
    );
  }
}
