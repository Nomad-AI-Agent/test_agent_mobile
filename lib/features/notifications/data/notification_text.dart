import 'package:easy_localization/easy_localization.dart';

/// The translation of [key], or [english] where no translations are loaded.
///
/// Tray and stored notification texts are also built before the app's
/// translations have loaded (startup) and in background isolates (push
/// handler, notification actions), where easy_localization has nothing
/// loaded and would return the key itself.
String trOrEnglish(
  String key,
  String english, {
  Map<String, String>? namedArgs,
}) {
  if (trExists(key)) return key.tr(namedArgs: namedArgs);
  var text = english;
  namedArgs?.forEach((name, value) => text = text.replaceAll('{$name}', value));
  return text;
}
