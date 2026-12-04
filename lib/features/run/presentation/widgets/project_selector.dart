import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';

/// Dropdown of projects, with a "No project" option.
class ProjectSelector extends StatelessWidget {
  final String? selectedProjectId;
  final List<({String id, String name})> projects;
  final ValueChanged<String?> onChanged;

  const ProjectSelector({
    super.key,
    required this.selectedProjectId,
    required this.projects,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DropdownButtonFormField<String?>(
      initialValue: selectedProjectId,
      isExpanded: true,
      dropdownColor: c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14.r),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 20.sp,
        color: c.textSecondary,
      ),
      style: TextStyle(fontSize: 14.sp, color: c.textPrimary),
      decoration: runInputDecoration(
        context,
        hint: context.tr(LocaleKeys.run_project_none),
        icon: Icons.folder_outlined,
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(
            context.tr(LocaleKeys.run_project_none),
            style: TextStyle(fontSize: 14.sp, color: c.textSecondary),
          ),
        ),
        ...projects.map(
          (p) => DropdownMenuItem<String?>(
            value: p.id,
            child: Text(
              p.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14.sp, color: c.textPrimary),
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
