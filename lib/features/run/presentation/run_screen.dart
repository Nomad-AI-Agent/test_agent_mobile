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
import 'package:test_agent_mobile/features/run/data/recent_urls_store.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/launch_bar.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_header.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/scope_section.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/story_section.dart';

class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({super.key});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  late final TextEditingController _url;
  late final TextEditingController _story;
  final _urlFocus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Start from what the form holds, so the fields always show exactly
    // what Launch would send (the form outlives this screen).
    final form = ref.read(runFormProvider);
    _url = TextEditingController(text: form.url);
    _story = TextEditingController(text: form.userStory);
    final notifier = ref.read(runFormProvider.notifier);
    _url.addListener(() => notifier.setUrl(_url.text));
    _story.addListener(() => notifier.setStory(_story.text));
  }

  @override
  void dispose() {
    _url.dispose();
    _story.dispose();
    _urlFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Start the run, then open its live view.
  Future<void> _launch() async {
    final router = GoRouter.of(context);
    FocusScope.of(context).unfocus();
    final result = await ref.read(runFormProvider.notifier).submit();
    if (!mounted) return;
    if (result == null) {
      _showUrlProblem();
      return;
    }
    if (result case CommandSuccess(value: final runId)) {
      // Empty the form so returning here can't launch the same run twice.
      _url.clear();
      _story.clear();
      ref.read(runFormProvider.notifier).clearAfterLaunch();
      router.pushNamed(Routes.runDetails, pathParameters: {'id': runId});
      // Good moment to offer "notify me when it finishes" (asked once).
      if (mounted) await maybeAskForNotifications(context, ref);
    } else {
      showCommandResult(ref, result);
    }
  }

  /// Takes the user to the URL that needs fixing (its error is shown there).
  void _showUrlProblem() {
    final form = ref.read(runFormProvider);
    if (form.urlError != null) {
      _urlFocus.requestFocus(); // also scrolls the field into view
    } else if (form.targetErrors.isNotEmpty && _scroll.hasClients) {
      // Targets are in step 1, at the top.
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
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
                controller: _scroll,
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
                      urlFocus: _urlFocus,
                      urlError: formState.urlError,
                      targetErrors: formState.targetErrors,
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
              hasStory: formState.hasStory,
              hasUrl: formState.hasUrl,
              onSubmit: _launch,
              isOffline: ref.watch(connectivityStreamProvider).value == false,
            ),
          ],
        ),
      ),
    );
  }
}
