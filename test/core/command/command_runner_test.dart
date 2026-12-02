import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_service.dart';
import 'package:test_agent_mobile/core/network/errors/api_error_model.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/features/notifications/data/repo_impl/mock_notifications_repo.dart';
import 'package:test_agent_mobile/features/notifications/domain/commands/notification_commands.dart';

class FakeCommand extends AppCommand<int> {
  FakeCommand({this.result = 1, this.error, this.wait});

  final int result;
  final Object? error;
  final Completer<void>? wait;
  int runs = 0;

  @override
  String get key => 'fake';

  @override
  String get failureMessage => 'Fallback message';

  @override
  Future<int> execute() async {
    runs++;
    await wait?.future;
    if (error != null) throw error!;
    return result;
  }
}

class FakeConnectivity implements ConnectivityService {
  bool online = true;

  @override
  Future<bool> get isConnected async => online;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

void main() {
  late ProviderContainer container;
  late CommandRunner runner;
  late FakeConnectivity connectivity;

  setUp(() {
    connectivity = FakeConnectivity();
    container = ProviderContainer(
      overrides: [connectivityServiceProvider.overrideWithValue(connectivity)],
    );
    runner = container.read(commandRunnerProvider.notifier);
  });
  tearDown(() => container.dispose());

  test('success returns the value', () async {
    final result = await runner.run(FakeCommand(result: 42));
    expect(result, isA<CommandSuccess<int>>());
    expect((result as CommandSuccess<int>).value, 42);
  });

  test("failure carries the server's reason", () async {
    final result = await runner.run(
      FakeCommand(
        error: const ApiException(
          ApiErrorModel(
            message: 'Invitation expired',
            type: ApiErrorType.badResponse,
            statusCode: 410,
          ),
        ),
      ),
    );
    expect((result as CommandFailure<int>).message, 'Invitation expired');
  });

  test('other failures use the fallback message', () async {
    final result = await runner.run(FakeCommand(error: StateError('boom')));
    expect((result as CommandFailure<int>).message, 'Fallback message');
  });

  test('a double tap runs it once; the key is free again after', () async {
    final gate = Completer<void>();
    final command = FakeCommand(wait: gate);

    final first = runner.run(command);
    expect(container.read(isCommandRunningProvider('fake')), isTrue);
    final second = await runner.run(command);
    expect(second, isA<CommandSkipped<int>>());

    gate.complete();
    await first;
    expect(command.runs, 1);
    expect(container.read(isCommandRunningProvider('fake')), isFalse);
  });

  test('the key is released after a failure too', () async {
    await runner.run(FakeCommand(error: StateError('boom')));
    expect(container.read(isCommandRunningProvider('fake')), isFalse);
  });

  test('undo of "mark all read" restores exactly the unread ones', () async {
    final repo = MockNotificationsRepo();
    final unreadBefore = {
      for (final n in await repo.getAll())
        if (!n.read) n.id,
    };
    expect(unreadBefore, isNotEmpty);

    final command = MarkAllReadCommand(repo);
    expect((await runner.run(command)).isSuccess, isTrue);
    expect((await repo.getAll()).every((n) => n.read), isTrue);
    expect(command.successMessage, contains('${unreadBefore.length}'));

    expect((await runner.undo(command)).isSuccess, isTrue);
    final unreadAfter = {
      for (final n in await repo.getAll())
        if (!n.read) n.id,
    };
    expect(unreadAfter, unreadBefore);
  });

  group('offline', () {
    test('a server action is not attempted and says so', () async {
      connectivity.online = false;
      final command = FakeCommand();

      final result = await runner.run(command);

      expect(command.runs, 0);
      expect(
        (result as CommandFailure<int>).message,
        CommandRunner.offlineMessage,
      );
      expect(result.error, isA<OfflineException>());
      expect(container.read(isCommandRunningProvider('fake')), isFalse);
    });

    test('it runs again once back online', () async {
      connectivity.online = false;
      final command = FakeCommand();
      await runner.run(command);

      connectivity.online = true;
      expect((await runner.run(command)).isSuccess, isTrue);
      expect(command.runs, 1);
    });

    test('local actions (mark all read, and its undo) work offline', () async {
      connectivity.online = false;
      final repo = MockNotificationsRepo();
      final command = MarkAllReadCommand(repo);

      expect((await runner.run(command)).isSuccess, isTrue);
      expect((await repo.getAll()).every((n) => n.read), isTrue);
      expect((await runner.undo(command)).isSuccess, isTrue);
      expect((await repo.getAll()).any((n) => !n.read), isTrue);
    });
  });
}
