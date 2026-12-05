import 'package:material_ui/material_ui.dart';

/// The languages the app ships translations for (`assets/translations`).
///
/// The device language is used on first launch when it is one of these,
/// otherwise English; a choice made in Settings is remembered.
abstract final class AppLocales {
  static const english = Locale('en');
  static const arabic = Locale('ar');

  static const supported = [english, arabic];
  static const path = 'assets/translations';
}
