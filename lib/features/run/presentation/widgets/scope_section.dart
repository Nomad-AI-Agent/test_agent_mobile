import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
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

  /// Focus of the single URL field (focused when its URL is missing).
  final FocusNode? urlFocus;

  /// What's wrong with the single URL / each target, as translation keys.
  final String? urlError;
  final Map<String, String> targetErrors;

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
    this.urlFocus,
    this.urlError,
    this.targetErrors = const {},
  });

  @override
  Widget build(BuildContext context) {
    return RunStepCard(
      step: 1,
      title: context.tr(LocaleKeys.run_scope_title),
      subtitle: context.tr(LocaleKeys.run_scope_subtitle),
      children: [
        RunFieldLabel(
          context.tr(LocaleKeys.run_scope_project),
          suffix: context.tr(LocaleKeys.run_scope_optional),
        ),
        projectsAsync.when(
          data: (result) {
            final projects = [
              for (final p in result.projects) (id: p.id, name: p.name),
            ];
            // A project that's no longer in the list (deleted elsewhere)
            // can't be the dropdown's value; the form also drops it.
            final selected = projects.any((p) => p.id == selectedProjectId)
                ? selectedProjectId
                : null;
            return ProjectSelector(
              // Rebuild when the project is set from outside (e.g. project details).
              key: ValueKey(selected),
              selectedProjectId: selected,
              projects: projects,
              onChanged: onProjectChanged,
            );
          },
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
                  targetErrors: targetErrors,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RunFieldLabel(context.tr(LocaleKeys.run_scope_targetUrl)),
                    TargetUrlInput(
                      controller: urlController,
                      focusNode: urlFocus,
                      errorText: urlError == null
                          ? null
                          : context.tr(urlError!),
                    ),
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
