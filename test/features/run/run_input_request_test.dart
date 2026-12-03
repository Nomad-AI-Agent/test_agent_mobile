import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_service.dart';
import 'package:test_agent_mobile/core/network/errors/api_error_model.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/features/run_details/presentation/logic/run_session_notifier.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';

const question = {
  'prompt': 'Enter the OTP sent to your phone',
  'input_type': 'text',
  'target': 'OTP field',
};

/// A running run whose agent may be waiting on [pending].
class InputRepo implements RunRepo {
  Map<String, dynamic>? pending;
  Object? submitError;
  final submitted = <String>[];
  int getRunCalls = 0;
  StreamController<Map<String, dynamic>>? live;

  @override
  Future<LatestRunModel> getRun(String id) async {
    getRunCalls++;
    return LatestRunModel(
      id: id,
      url: 'https://example.com',
      story: 'story',
      createdAt: 0,
      overallStatus: 'running',
      totalDurationMs: 0,
      waitingForInput: pending != null ? true : null,
      inputRequest: pending == null
          ? null
          : RunInputRequestModel.fromJson(pending!),
    );
  }

  @override
  Stream<Map<String, dynamic>> runEvents(String id) {
    live = StreamController<Map<String, dynamic>>();
    return live!.stream;
  }

  @override
  Future<void> submitRunInput(String id, String value) async {
    if (submitError != null) throw submitError!;
    submitted.add(value);
    pending = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Online implements ConnectivityService {
  @override
  Future<bool> get isConnected async => true;
  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

Future<(ProviderContainer, InputRepo)> start(
  WidgetTester tester, {
  Map<String, dynamic>? pending,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = InputRepo()..pending = pending;
  final container = ProviderContainer(
    overrides: [
      runRepoProvider.overrideWithValue(repo),
      watchedRunsStoreProvider.overrideWithValue(WatchedRunsStore(prefs)),
      connectivityServiceProvider.overrideWithValue(Online()),
    ],
  );
  addTearDown(container.dispose);
  container.listen(runSessionProvider('r1'), (_, _) {});
  await tester.pump();
  await tester.pump();
  return (container, repo);
}

RunInputRequestModel? pendingOf(ProviderContainer c) =>
    c.read(runSessionProvider('r1')).value?.pendingInput;

void main() {
  testWidgets('an input_request event shows the question', (tester) async {
    final (c, repo) = await start(tester);
    expect(pendingOf(c), isNull);

    repo.live!.add({'type': 'input_request', ...question});
    await tester.pump();

    expect(pendingOf(c)?.prompt, question['prompt']);
  });

  testWidgets('opening a run that is already waiting shows the question', (
    tester,
  ) async {
    final (c, _) = await start(tester, pending: question);
    expect(pendingOf(c)?.target, 'OTP field');
  });

  testWidgets('answering sends the value and hides the question', (
    tester,
  ) async {
    final (c, repo) = await start(tester, pending: question);

    final result = await c
        .read(runSessionProvider('r1').notifier)
        .submitInput('123456');

    expect(result.isSuccess, isTrue);
    expect(repo.submitted, ['123456']);
    expect(pendingOf(c), isNull);
  });

  testWidgets('the replayed question is not asked again after answering', (
    tester,
  ) async {
    final (c, repo) = await start(tester, pending: question);
    await c.read(runSessionProvider('r1').notifier).submitInput('123456');

    // Reconnecting replays every event from the start.
    repo.live!.add({'type': 'input_request', ...question});
    await tester.pump();
    expect(pendingOf(c), isNull);

    // A new step, then the same question again: that's a real new ask.
    repo.live!.add({'type': 'step', 'step_index': 0, 'status': 'pass'});
    repo.live!.add({'type': 'input_request', ...question});
    await tester.pump();
    expect(pendingOf(c), isNotNull);
  });

  testWidgets('skip sends an empty value', (tester) async {
    final (c, repo) = await start(tester, pending: question);
    await c.read(runSessionProvider('r1').notifier).submitInput('');
    expect(repo.submitted, ['']);
    expect(pendingOf(c), isNull);
  });

  testWidgets('"no input pending" (400) hides the question and reloads', (
    tester,
  ) async {
    final (c, repo) = await start(tester, pending: question);
    repo
      ..pending =
          null // answered elsewhere (e.g. on the website)
      ..submitError = const ApiException(
        ApiErrorModel(
          message: 'No input request pending for this run',
          type: ApiErrorType.badResponse,
          statusCode: 400,
        ),
      );
    final loads = repo.getRunCalls;

    final result = await c
        .read(runSessionProvider('r1').notifier)
        .submitInput('x');
    await tester.pump();

    expect(result.isSuccess, isFalse);
    expect(pendingOf(c), isNull);
    expect(repo.getRunCalls, greaterThan(loads));
  });

  testWidgets('a network failure keeps the question to try again', (
    tester,
  ) async {
    final (c, repo) = await start(tester, pending: question);
    repo.submitError = const ApiException(
      ApiErrorModel(
        message: 'x',
        type: ApiErrorType.connectionError,
        statusCode: -1,
      ),
    );
    await c.read(runSessionProvider('r1').notifier).submitInput('x');
    expect(pendingOf(c), isNotNull);
  });

  group('RunInputRequestModel hints', () {
    RunInputRequestModel ask(String prompt, {String type = 'text'}) =>
        RunInputRequestModel(prompt: prompt, inputType: type);

    test('passwords and PINs are secret', () {
      expect(ask('Enter your password').isSecret, isTrue);
      expect(ask('Enter your PIN').isSecret, isTrue);
      expect(ask('x', type: 'password').isSecret, isTrue);
      expect(ask('Enter a spinning speed').isSecret, isFalse);
      expect(ask('Search term').isSecret, isFalse);
    });

    test('emails get the email keyboard', () {
      expect(ask('Enter your email').isEmail, isTrue);
      expect(ask('Enter your name').isEmail, isFalse);
    });
  });
}
