import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/design/widgets/command_feedback.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notification_prompt.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_form_notifier.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_providers.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/launch_bar.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_header.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/scope_section.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/story_section.dart';
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';

class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({super.key});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  final _url = TextEditingController();
  final _story = TextEditingController();

  @override
  void initState() {
    super.initState();
    final form = ref.read(runFormProvider.notifier);
    _url.addListener(() => form.setUrl(_url.text));
    _story.addListener(() => form.setStory(_story.text));
  }

  @override
  void dispose() {
    _url.dispose();
    _story.dispose();
    super.dispose();
  }

  /// Start the run, then open its live view.
  Future<void> _launch() async {
    final router = GoRouter.of(context);
    FocusScope.of(context).unfocus();
    final CommandResult<String>? result;
    try {
      result = await ref.read(runFormProvider.notifier).submit();
    } on RunFormException catch (e) {
      AppSnackBar.show(e.message, tone: SnackTone.warning);
      return;
    }
    if (result == null) return;
    if (result case CommandSuccess(value: final runId)) {
      router.pushNamed(Routes.runDetails, pathParameters: {'id': runId});
      // Good moment to offer "notify me when it finishes" (asked once).
      if (mounted) await maybeAskForNotifications(context, ref);
    } else {
      showCommandResult(ref, result);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      urlController: _url,
                      recentUrls: recentUrls,
                      onRecentUrlSelected: (url) => _url.text = url,
                      targets: formState.targets,
                      onAddTarget: notifier.addTarget,
                      onRemoveTarget: notifier.removeTarget,
                      onTargetChanged: notifier.updateTarget,
                    ),
                    SizedBox(height: 14.h),
                    StorySection(controller: _story),
                  ],
                ),
              ),
            ),
            LaunchBar(
              canSubmit: formState.canSubmit,
              isSubmitting: formState.isSubmitting,
              onSubmit: _launch,
              isOffline: ref.watch(connectivityStreamProvider).value == false,
            ),
          ],
        ),
      ),
    );
  }
}
