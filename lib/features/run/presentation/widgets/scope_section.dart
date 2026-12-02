import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/projects_result.dart';
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/multi_target_section.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/project_selector.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/project_selector_states.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/recent_urls.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_field_label.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_step_card.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/target_mode_switch.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/target_url_input.dart';

/// Step 1: project + where the agent starts (one URL, or several roles).
class ScopeSection extends StatelessWidget {
  final String? selectedProjectId;
  final AsyncValue<ProjectsResult> projectsAsync;
  final ValueChanged<String?> onProjectChanged;
  final VoidCallback onRetryProjects;

  final bool multiRoleEnabled;
  final ValueChanged<bool> onMultiRoleChanged;

  // Single-target mode
  final TextEditingController urlController;
  final List<String> recentUrls;
  final ValueChanged<String> onRecentUrlSelected;

  // Multi-target mode
  final List<TargetRow> targets;
  final VoidCallback onAddTarget;
  final ValueChanged<String> onRemoveTarget;
  final void Function(String id, {String? url, String? role}) onTargetChanged;

  const ScopeSection({
    super.key,
    required this.selectedProjectId,
    required this.projectsAsync,
    required this.onProjectChanged,
    required this.onRetryProjects,
    required this.multiRoleEnabled,
    required this.onMultiRoleChanged,
    required this.urlController,
    required this.recentUrls,
    required this.onRecentUrlSelected,
    required this.targets,
    required this.onAddTarget,
    required this.onRemoveTarget,
    required this.onTargetChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RunStepCard(
      step: 1,
      title: 'Where should Nomad test?',
      subtitle:
          'Pick a starting point. Group the run under a project if you like.',
      children: [
        const RunFieldLabel('Project', suffix: 'optional'),
        projectsAsync.when(
          data: (result) => ProjectSelector(
            // Rebuild when the project is set from outside (e.g. project details).
            key: ValueKey(selectedProjectId),
            selectedProjectId: selectedProjectId,
            projects: result.projects
                .map((p) => (id: p.id, name: p.name))
                .toList(),
            onChanged: onProjectChanged,
          ),
          loading: () => const ProjectSelectorLoading(),
          error: (_, _) => ProjectSelectorError(onRetry: onRetryProjects),
        ),
        SizedBox(height: 18.h),
        TargetModeSwitch(
          multiRole: multiRoleEnabled,
          onChanged: onMultiRoleChanged,
        ),
        SizedBox(height: 18.h),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: multiRoleEnabled
              ? MultiTargetSection(
                  targets: targets,
                  onAddTarget: onAddTarget,
                  onRemoveTarget: onRemoveTarget,
                  onTargetChanged: onTargetChanged,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RunFieldLabel('Target URL'),
                    TargetUrlInput(controller: urlController),
                    SizedBox(height: 14.h),
                    RecentUrls(
                      urls: recentUrls,
                      onSelected: onRecentUrlSelected,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
