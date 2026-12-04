import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';

/// Tells the user how a command went: the failure reason, or its success
/// message, with an Undo button for undoable commands.
void showCommandResult(WidgetRef ref, CommandResult<Object?> result) {
  final String? text = switch (result) {
    CommandFailure(:final message) => message,
    CommandSuccess(:final command) => command.successMessage,
    CommandSkipped() => null,
  };
  if (text == null) return;

  final command = result.command;
  final canUndo = result.isSuccess && command is UndoableCommand<Object?>;
  AppSnackBar.show(
    text,
    tone: result.isSuccess ? SnackTone.success : SnackTone.error,
    actionLabel: canUndo ? LocaleKeys.common_undo.tr() : null,
    onAction: canUndo
        ? () async {
            final undone = await ref
                .read(commandRunnerProvider.notifier)
                .undo(command);
            showCommandResult(ref, undone);
          }
        : null,
  );
}

/// Runs [command] and shows its result. Returns the result for callers that
/// need the value (e.g. a new run's id).
Future<CommandResult<T>> runCommand<T>(
  WidgetRef ref,
  AppCommand<T> command,
) async {
  final result = await ref.read(commandRunnerProvider.notifier).run(command);
  showCommandResult(ref, result);
  return result;
}
