import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/refresh_on_reconnect.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/runs_result.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';

/// How many recent runs the dashboard shows (only these are downloaded).
const int dashboardRecentRunsLimit = 10;

/// The dashboard's most recent runs.
class LatestRunsNotifier extends AsyncNotifier<RunsResult> {
  @override
  Future<RunsResult> build() async {
    ref.watch(sessionEpochProvider); // reload for a new sign-in
    ref.watch(runsRevisionProvider); // reload when a run starts/ends
    refreshOnReconnect(ref, refresh);
    return _load();
  }

  Future<RunsResult> _load() =>
      ref.read(getRunsUseCaseProvider).execute(limit: dashboardRecentRunsLimit);

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }
}

final latestRunsProvider =
    AsyncNotifierProvider<LatestRunsNotifier, RunsResult>(
      LatestRunsNotifier.new,
    );
