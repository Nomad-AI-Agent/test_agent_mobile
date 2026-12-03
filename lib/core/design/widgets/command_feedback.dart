import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';

/// Tells the user how a command went: the failure reason, or its success
/// message, with an Undo button for undoable commands.
void showCommandResult(
  ScaffoldMessengerState messenger,
  WidgetRef ref,
  CommandResult<Object?> result,
) {
  final String? text = switch (result) {
    CommandFailure(:final message) => message,
    CommandSuccess(:final command) => command.successMessage,
    CommandSkipped() => null,
  };
  if (text == null) return;

  final command = result.command;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: result.isSuccess && command is UndoableCommand<Object?>
            ? SnackBarAction(
                label: 'Undo',
                onPressed: () async {
                  final undone = await ref
                      .read(commandRunnerProvider.notifier)
                      .undo(command);
                  showCommandResult(messenger, ref, undone);
                },
              )
            : null,
      ),
    );
}

/// Runs [command] and shows its result. Returns the result for callers that
/// need the value (e.g. a new run's id).
Future<CommandResult<T>> runCommand<T>(
  BuildContext context,
  WidgetRef ref,
  AppCommand<T> command,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref.read(commandRunnerProvider.notifier).run(command);
  showCommandResult(messenger, ref, result);
  return result;
}
