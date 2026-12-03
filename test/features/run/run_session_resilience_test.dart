import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_service.dart';
import 'package:test_agent_mobile/features/run_details/presentation/logic/run_session_notifier.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';

class FakeRepo implements RunRepo {
  FakeRepo(this.status);

  String status;
  int getRunCalls = 0;
  int streamsOpened = 0;
  StreamController<Map<String, dynamic>>? live;

  @override
  Future<LatestRunModel> getRun(String id) async {
    getRunCalls++;
    return LatestRunModel(
      id: id,
      url: 'https://example.com',
      story: 'story',
      createdAt: 0,
      overallStatus: status,
      paused: status == 'paused',
      totalDurationMs: 0,
    );
  }

  @override
  Stream<Map<String, dynamic>> runEvents(String id) {
    streamsOpened++;
    live = StreamController<Map<String, dynamic>>();
    return live!.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class OnlineConnectivity implements ConnectivityService {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

Future<(ProviderContainer, FakeRepo)> start(
  WidgetTester tester,
  String status,
) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = FakeRepo(status);
  final container = ProviderContainer(
    overrides: [
      runRepoProvider.overrideWithValue(repo),
      watchedRunsStoreProvider.overrideWithValue(WatchedRunsStore(prefs)),
      connectivityServiceProvider.overrideWithValue(OnlineConnectivity()),
    ],
  );
  addTearDown(container.dispose);
  // Keep the (auto-dispose) session alive, like the open run screen does.
  container.listen(runSessionProvider('r1'), (_, _) {});
  await tester.pump(); // load + open the live feed
  await tester.pump();
  return (container, repo);
}

void main() {
  testWidgets('a silent live feed is checked and reopened', (tester) async {
    final (_, repo) = await start(tester, 'running');
    expect(repo.streamsOpened, 1);
    final loads = repo.getRunCalls;

    await tester.pump(
      RunSessionNotifier.silenceLimit + const Duration(seconds: 1),
    );
    await tester.pump();

    expect(repo.getRunCalls, greaterThan(loads)); // asked the server
    expect(repo.streamsOpened, 2); // and reconnected, as it's still running
  });

  testWidgets('events keep the feed alive (no needless reconnect)', (
    tester,
  ) async {
    final (_, repo) = await start(tester, 'running');
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 60));
      repo.live!.add({'type': 'step', 'step_index': i, 'status': 'pass'});
      await tester.pump();
    }
    expect(repo.streamsOpened, 1);
  });

  testWidgets('an unknown event reloads the run', (tester) async {
    final (_, repo) = await start(tester, 'running');
    final loads = repo.getRunCalls;

    repo.live!.add({'type': 'something_new'});
    await tester.pump(const Duration(seconds: 2));

    expect(repo.getRunCalls, loads + 1);
  });

  testWidgets(
    'a paused run is re-checked, and resumes when resumed elsewhere',
    (tester) async {
      final (_, repo) = await start(tester, 'paused');
      expect(repo.streamsOpened, 0); // paused: no live feed

      repo.status = 'running'; // resumed from the website
      await tester.pump(
        RunSessionNotifier.pausedCheckEvery + const Duration(seconds: 1),
      );
      await tester.pump();

      expect(repo.streamsOpened, 1); // picked it up and went live again
    },
  );

  testWidgets('back from the background: reload and restart the feed', (
    tester,
  ) async {
    final (_, repo) = await start(tester, 'running');
    final loads = repo.getRunCalls;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();

    expect(repo.getRunCalls, greaterThan(loads));
    expect(repo.streamsOpened, 2); // the old feed may be dead: fresh one
  });
}
