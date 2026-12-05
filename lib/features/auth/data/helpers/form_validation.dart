import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return LocaleKeys.auth_validation_passwordRequired.tr();
  }
  if (value.length < 6) {
    return LocaleKeys.auth_validation_passwordTooShort.tr(
      namedArgs: {'min': '6'},
    );
  }
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return LocaleKeys.auth_validation_emailRequired.tr();
  }
  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailRegex.hasMatch(value.trim())) {
    return LocaleKeys.auth_validation_emailInvalid.tr();
  }
  return null;
}
