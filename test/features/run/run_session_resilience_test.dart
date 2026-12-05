import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_service.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/features/run_details/domain/run_session_state.dart';
import 'package:test_agent_mobile/features/run_details/presentation/logic/run_session_notifier.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';

class FakeRepo implements RunRepo {
  FakeRepo(this.status);

  String status;

  /// The server is unreachable: [getRun] throws.
  bool failing = false;
  int getRunCalls = 0;
  int streamsOpened = 0;
  StreamController<Map<String, dynamic>>? live;

  @override
  Future<LatestRunModel> getRun(String id) async {
    getRunCalls++;
    if (failing) throw Exception('server unreachable');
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

  testWidgets('a run that finished while the feed was down shows its report', (
    tester,
  ) async {
    final (container, repo) = await start(tester, 'running');

    repo.status = 'pass'; // finished on the server meanwhile
    await tester.pump(
      RunSessionNotifier.silenceLimit + const Duration(seconds: 1),
    );
    await tester.pump();

    final session = container.read(runSessionProvider('r1')).requireValue;
    expect(session.run.effectiveStatus, RunStatus.pass);
    expect(session.live, isNull); // not stuck on "reconnecting"
  });

  testWidgets('retries keep going while the server is unreachable, then '
      'offer Reconnect', (tester) async {
    final (container, repo) = await start(tester, 'running');
    LiveStatus? live() =>
        container.read(runSessionProvider('r1')).requireValue.live;

    repo.failing = true;
    repo.live!.addError(Exception('feed dropped'));
    await tester.pump();
    expect(live(), LiveStatus.reconnecting);

    // Each retry fails; after the last one the user gets Reconnect.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 11));
      await tester.pump();
    }
    expect(live(), LiveStatus.disconnected);

    repo.failing = false; // server back: Reconnect works
    await container.read(runSessionProvider('r1').notifier).reconnect();
    await tester.pump();
    expect(repo.streamsOpened, 2);
  });

  testWidgets('a step arriving after Pause keeps the pause pending', (
    tester,
  ) async {
    final (container, repo) = await start(tester, 'running');

    repo.live!.add({'type': 'pause_requested'});
    await tester.pump();
    repo.live!.add({'type': 'step', 'step_index': 0, 'status': 'pass'});
    await tester.pump();

    final session = container.read(runSessionProvider('r1')).requireValue;
    expect(session.run.effectiveStatus, RunStatus.pauseRequested);
    expect(session.live, LiveStatus.pauseRequested);
    expect(session.steps, hasLength(1));
  });

  testWidgets('an event with unexpected fields reloads the run instead of '
      'being lost', (tester) async {
    final (_, repo) = await start(tester, 'running');
    final loads = repo.getRunCalls;

    // overall_status should be a string.
    repo.live!.add({'type': 'finished', 'overall_status': 42});
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);
    expect(repo.getRunCalls, loads + 1);
  });

  testWidgets('a status the app does not know is re-checked, not treated as '
      'finished', (tester) async {
    final (_, repo) = await start(tester, 'queued');
    expect(repo.streamsOpened, 0);

    repo.status = 'running'; // it started
    await tester.pump(
      RunSessionNotifier.pausedCheckEvery + const Duration(seconds: 1),
    );
    await tester.pump();

    expect(repo.streamsOpened, 1); // now followed live
  });

  testWidgets('controls that no longer apply are not sent', (tester) async {
    final (container, _) = await start(tester, 'pass');
    final notifier = container.read(runSessionProvider('r1').notifier);

    // E.g. Stop confirmed after the run had already finished.
    expect(await notifier.cancel(), isA<CommandSkipped<void>>());
    expect(await notifier.pause(), isA<CommandSkipped<void>>());
  });

  testWidgets('a run that has not started cannot be paused', (tester) async {
    final (container, _) = await start(tester, 'pending');
    final notifier = container.read(runSessionProvider('r1').notifier);
    expect(await notifier.pause(), isA<CommandSkipped<void>>());
  });

  testWidgets('pull-to-refresh reports a failure', (tester) async {
    final (container, repo) = await start(tester, 'pass');
    final notifier = container.read(runSessionProvider('r1').notifier);

    expect(await notifier.refresh(), isTrue);
    repo.failing = true;
    expect(await notifier.refresh(), isFalse);
  });
}
