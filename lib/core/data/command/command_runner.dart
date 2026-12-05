import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';

/// Runs [AppCommand]s. Its state is the set of command keys running now,
/// so any widget can show a spinner with `isCommandRunningProvider(key)`.
class CommandRunner extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Runs [command] unless the same key is already running.
  /// Never throws: failures come back as [CommandFailure].
  Future<CommandResult<T>> run<T>(AppCommand<T> command) async {
    if (state.contains(command.key)) return CommandSkipped(command);
    // Claim the key before anything async, so a double tap can't slip in
    // while the connectivity check is running.
    state = {...state, command.key};
    try {
      if (command.requiresNetwork &&
          !await ref.read(connectivityServiceProvider).isConnected) {
        log('offline, not run: ${command.key}', name: 'command');
        return CommandFailure(
          command,
          offlineMessage,
          const OfflineException(),
        );
      }
      final value = await command.execute();
      log('ok: ${command.key}', name: 'command');
      return CommandSuccess(command, value);
    } catch (e) {
      log('failed: ${command.key}: $e', name: 'command');
      return CommandFailure(command, messageFor(e, command.failureMessage), e);
    } finally {
      state = {...state}..remove(command.key);
    }
  }

  /// Reverts an undoable command that succeeded.
  Future<CommandResult<void>> undo(UndoableCommand<Object?> command) =>
      run(_UndoCommand(command));

  static String get offlineMessage => LocaleKeys.errors_offline.tr();

  /// The server's reason when there is one, else [fallback].
  static String messageFor(Object error, String fallback) =>
      error is ApiException && error.message.isNotEmpty
      ? error.message
      : fallback;
}

/// Runs an undo through the same runner (busy state, logging, errors).
class _UndoCommand extends AppCommand<void> {
  const _UndoCommand(this.original);

  final UndoableCommand<Object?> original;

  @override
  String get key => 'undo:${original.key}';

  @override
  String get failureMessage => LocaleKeys.core_undoFailed.tr();

  @override
  bool get requiresNetwork => original.requiresNetwork;

  @override
  Future<void> execute() => original.undo();
}

/// A command needed the server while the device was offline.
class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => CommandRunner.offlineMessage;
}

final commandRunnerProvider = NotifierProvider<CommandRunner, Set<String>>(
  CommandRunner.new,
);

/// Whether the command with [key] is running (for spinners / disabling).
final isCommandRunningProvider = Provider.family<bool, String>(
  (ref, key) => ref.watch(commandRunnerProvider).contains(key),
);
