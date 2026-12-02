import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_form_notifier.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_providers.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/launch_bar.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_header.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/scope_section.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/story_section.dart';

class RunScreen extends ConsumerWidget {
  const RunScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(runFormProvider);
    final notifier = ref.read(runFormProvider.notifier);
    final projectsAsync = ref.watch(projectsListProvider);
    final recentUrls = ref.watch(recentUrlsProvider);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RunHeader(),
                    SizedBox(height: 24.h),
                    ScopeSection(
                      selectedProjectId: formState.selectedProjectId,
                      projectsAsync: projectsAsync,
                      onProjectChanged: notifier.setProject,
                      onRetryProjects: () =>
                          ref.read(projectsListProvider.notifier).refresh(),
                      multiRoleEnabled: formState.multiRoleEnabled,
                      onMultiRoleChanged: notifier.setMultiRole,
                      urlController: notifier.urlController,
                      recentUrls: recentUrls,
                      onRecentUrlSelected: notifier.setUrlFromRecent,
                      targets: formState.targets,
                      onAddTarget: notifier.addTarget,
                      onRemoveTarget: notifier.removeTarget,
                    ),
                    SizedBox(height: 14.h),
                    StorySection(controller: notifier.userStoryController),
                  ],
                ),
              ),
            ),
            LaunchBar(
              canSubmit: formState.canSubmit,
              isSubmitting: formState.isSubmitting,
              onSubmit: notifier.submit,
            ),
          ],
        ),
      ),
    );
  }
}
