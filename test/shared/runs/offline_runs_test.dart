import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/core/network/errors/api_error_model.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_control_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_local_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_remote_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_stream_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';
import 'package:test_agent_mobile/shared/runs/data/repo_impl/run_repo_impl.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/finished_runs_checker.dart';

LatestRunModel run(String id, String status) => LatestRunModel(
  id: id,
  url: 'https://example.com',
  story: 'story',
  createdAt: 0,
  overallStatus: status,
  totalDurationMs: 0,
);

ApiException apiError(int status, ApiErrorType type) =>
    ApiException(ApiErrorModel(message: 'x', type: type, statusCode: status));

final offlineError = apiError(-1, ApiErrorType.connectionError);
final notFound = apiError(404, ApiErrorType.badResponse);

/// Server: answers from [runs], or throws [error] for every call.
class FakeControl implements RunControlDataSource {
  FakeControl({this.runs = const {}, this.error});
  final Map<String, LatestRunModel> runs;
  final Object? error;
  final asked = <String>[];

  @override
  Future<LatestRunModel> getRun(String id) async {
    asked.add(id);
    if (error != null) throw error!;
    final r = runs[id];
    if (r == null) throw notFound;
    return r;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeLocal implements RunLocalDataSource {
  final saved = <String, LatestRunModel>{};

  @override
  Future<LatestRunModel?> getById(String id) async => saved[id];

  @override
  Future<void> cacheRuns(List<LatestRunModel> runs) async {
    for (final r in runs) {
      saved[r.id] = r;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Unused
    implements RunRemoteDataSource, RunStreamDataSource, FetchStrategy {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RunRepoImpl repo(FakeControl control, FakeLocal local) => RunRepoImpl(
  strategy: Unused(),
  local: local,
  remote: Unused(),
  control: control,
  stream: Unused(),
);

Future<WatchedRunsStore> watched({DateTime Function()? clock}) async {
  SharedPreferences.setMockInitialValues({});
  return WatchedRunsStore(await SharedPreferences.getInstance(), clock: clock);
}

void main() {
  group('opening a run offline', () {
    test('online: fresh from the server, and saved', () async {
      final local = FakeLocal();
      final r = repo(FakeControl(runs: {'r1': run('r1', 'running')}), local);
      expect((await r.getRun('r1')).overallStatus, 'running');
      expect(local.saved, contains('r1'));
    });

    test('network down: the saved copy', () async {
      final local = FakeLocal()..saved['r1'] = run('r1', 'running');
      final r = repo(FakeControl(error: offlineError), local);
      expect((await r.getRun('r1')).id, 'r1');
    });

    test('deleted (404): never the saved copy', () async {
      final local = FakeLocal()..saved['r1'] = run('r1', 'running');
      final r = repo(FakeControl(error: notFound), local);
      expect(() => r.getRun('r1'), throwsA(isA<ApiException>()));
    });
  });

  group('WatchedRunsStore', () {
    test('watch / unwatch', () async {
      final s = await watched();
      s.watch('a');
      s.watch('b');
      s.watch('a'); // no duplicates
      expect(s.ids, ['b', 'a']);
      s.unwatch('b');
      expect(s.ids, ['a']);
    });

    test('old entries expire', () async {
      var now = DateTime(2026, 12, 3);
      final s = await watched(clock: () => now);
      s.watch('a');
      now = now.add(WatchedRunsStore.maxAge + const Duration(minutes: 1));
      expect(s.ids, isEmpty);
    });

    test('keeps at most maxRuns', () async {
      final s = await watched();
      for (var i = 0; i < WatchedRunsStore.maxRuns + 5; i++) {
        s.watch('r$i');
      }
      expect(s.ids.length, WatchedRunsStore.maxRuns);
      expect(s.ids.last, 'r${WatchedRunsStore.maxRuns + 4}');
    });
  });

  group('FinishedRunsChecker', () {
    late WatchedRunsStore store;
    late List<String> reported;

    setUp(() async {
      store = await watched();
      reported = [];
    });

    FinishedRunsChecker checker(FakeControl control, {bool online = true}) =>
        FinishedRunsChecker(
          repo: repo(control, FakeLocal()),
          watched: store,
          isOnline: () async => online,
          onFinished: (r) async => reported.add(r.id),
        );

    test('reports finished runs once and stops watching them', () async {
      store
        ..watch('done')
        ..watch('busy');
      final c = checker(
        FakeControl(
          runs: {'done': run('done', 'pass'), 'busy': run('busy', 'running')},
        ),
      );
      await c.check();
      expect(reported, ['done']);
      expect(store.ids, ['busy']);

      await c.check();
      expect(reported, ['done']); // not again
    });

    test('a deleted run is dropped silently', () async {
      store.watch('gone');
      await checker(FakeControl()).check();
      expect(reported, isEmpty);
      expect(store.ids, isEmpty);
    });

    test('offline: no requests at all', () async {
      store.watch('r1');
      final control = FakeControl(runs: {'r1': run('r1', 'pass')});
      await checker(control, online: false).check();
      expect(control.asked, isEmpty);
      expect(store.ids, ['r1']);
    });

    test('a run waiting for input is reported once per question', () async {
      store.watch('r1');
      final asking = run('r1', 'running').copyWith(
        waitingForInput: true,
        inputRequest: const RunInputRequestModel(prompt: 'OTP?'),
      );
      final needs = <String>[];
      final c = FinishedRunsChecker(
        repo: repo(FakeControl(runs: {'r1': asking}), FakeLocal()),
        watched: store,
        isOnline: () async => true,
        onFinished: (r) async => reported.add(r.id),
        onNeedsInput: (r) async => needs.add(r.inputRequest!.prompt),
      );
      await c.check();
      await c.check();
      expect(needs, ['OTP?']);
      expect(reported, isEmpty);
      expect(store.ids, ['r1']); // still watched
    });

    test('a network error keeps it for next time', () async {
      store.watch('r1');
      await checker(FakeControl(error: offlineError)).check();
      expect(reported, isEmpty);
      expect(store.ids, ['r1']);
    });
  });
}
