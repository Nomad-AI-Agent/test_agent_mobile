import 'dart:async';

import 'helpers/l10n.dart';

/// Runs before every test file: load the English translations so code that
/// calls `.tr()` (commands, error messages) gets real text.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  loadTestTranslations();
  await testMain();
}
