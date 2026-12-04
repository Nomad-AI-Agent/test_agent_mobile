// Test-only access to easy_localization's internals, so tests get real
// English text without mounting the async-loading EasyLocalization widget.
// ignore_for_file: implementation_imports
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Loads `assets/translations/<lang>.json` for `.tr()` / `.plural()`.
/// Runs for every test via `test/flutter_test_config.dart`.
void loadTestTranslations([String lang = 'en']) {
  final json = File('assets/translations/$lang.json').readAsStringSync();
  Localization.load(
    Locale(lang),
    translations: Translations(jsonDecode(json) as Map<String, dynamic>),
    ignorePluralRules: false,
  );
}

/// Add to a test's `MaterialApp(localizationsDelegates: ...)` so widgets
/// can use `context.tr(...)`.
const testLocalizationsDelegates = <LocalizationsDelegate<Object>>[
  _LoadedLocalizationDelegate(),
];

class _LoadedLocalizationDelegate extends LocalizationsDelegate<Localization> {
  const _LoadedLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Localization> load(Locale locale) =>
      SynchronousFuture(Localization.instance);

  @override
  bool shouldReload(_LoadedLocalizationDelegate old) => false;
}
