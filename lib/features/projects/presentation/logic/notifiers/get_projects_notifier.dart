import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/connectivity/refresh_on_reconnect.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/projects_result.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';

class ProjectsListNotifier extends AsyncNotifier<ProjectsResult> {
  @override
  Future<ProjectsResult> build() async {
    ref.watch(sessionEpochProvider); // reload for a new sign-in
    ref.watch(runsRevisionProvider); // run counts change
    refreshOnReconnect(ref, refresh);

    final usecase = ref.watch(getProjectsUseCase);
    return usecase.execute();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final usecase = ref.read(getProjectsUseCase);
      return usecase.execute();
    });
  }
}

final projectsListProvider =
    AsyncNotifierProvider<ProjectsListNotifier, ProjectsResult>(
      ProjectsListNotifier.new,
    );
