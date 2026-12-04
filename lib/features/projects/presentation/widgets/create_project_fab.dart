import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/create_project_sheet.dart';

/// Opens the "New project" bottom sheet. Also used by the empty state.
void showCreateProjectSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const CreateProjectSheet(),
  );
}

/// Pill-shaped "+ New project" button.
class CreateProjectFab extends StatelessWidget {
  const CreateProjectFab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FloatingActionButton.extended(
      onPressed: () => showCreateProjectSheet(context),
      backgroundColor: c.primary,
      foregroundColor: c.surface,
      elevation: 2,
      shape: const StadiumBorder(),
      icon: Icon(Icons.add_rounded, size: 20.sp),
      label: Text(
        context.tr(LocaleKeys.projects_newProject),
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
      ),
    );
  }
}
