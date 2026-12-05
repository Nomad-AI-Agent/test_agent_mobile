import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/connectivity/refresh_on_reconnect.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/dashboard_result.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/logic/dashboard_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';

class DashboardNotifier extends AsyncNotifier<DashboardResult> {
  @override
  Future<DashboardResult> build() async {
    ref.watch(sessionEpochProvider); // reload for a new sign-in
    ref.watch(runsRevisionProvider); // stats change when a run starts/ends
    refreshOnReconnect(ref, refresh);

    final usecase = ref.watch(getDashboardStatusUseCaseProvider);
    return usecase.execute();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final usecase = ref.read(getDashboardStatusUseCaseProvider);
      return usecase.execute();
    });
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardResult>(
      DashboardNotifier.new,
    );
