/// Spots passwords, PINs and one-time codes from the words around a value
/// (a field name, a prompt, a step description), so they can be hidden.
abstract final class SensitiveText {
  static const mask = '••••••';

  static final _secret = RegExp(
    r'password|passwd|passcode|passphrase|secret|\bpin\b|\bcvv\b|\bcvc\b|'
    r'card ?number|api[ _-]?key|access[ _-]?token|private[ _-]?key|'
    r'type="?password',
    caseSensitive: false,
  );

  static final _oneTimeCode = RegExp(
    r'\botp\b|one[- ]time|verification code|security code|auth(entication)? '
    r'code|sms code|confirmation code|2fa|two[- ]factor|\bmfa\b|'
    r'login code|access code',
    caseSensitive: false,
  );

  /// A password, PIN or similar: hide it while typing and everywhere after.
  static bool isSecret(String? text) => text != null && _secret.hasMatch(text);

  /// A one-time code (OTP, 2FA, SMS code): short-lived, so it can be typed
  /// visibly, but it's still never shown again or logged.
  static bool isOneTimeCode(String? text) =>
      text != null && _oneTimeCode.hasMatch(text);

  static bool isSensitive(String? text) =>
      isSecret(text) || isOneTimeCode(text);

  /// JSON keys whose value is always a credential.
  static const credentialKeys = {
    'password',
    'current_password',
    'new_password',
    'confirm_password',
    'access_token',
    'refresh_token',
    'token',
    'otp',
  };

  /// Keys describing what a sibling `value` was typed into.
  static const _contextKeys = ['target', 'description', 'prompt', 'action'];

  /// Copy of [json] (recursively) with credentials and sensitive typed
  /// values replaced by [mask]. A `value` is hidden when the keys next to it
  /// (target, description, prompt…) say it's a password or a code.
  static Object? redact(Object? json) {
    if (json is List) return [for (final e in json) redact(e)];
    if (json is! Map) return json;
    final context = _contextKeys
        .map((k) => json[k])
        .whereType<String>()
        .join(' ');
    final hideValue = isSensitive(context);
    // The secret may also be repeated in the text around it
    // ("Typed 'hunter2' into the password field").
    final secret = hideValue ? json['value']?.toString() : null;
    Object? scrub(Object? v) =>
        secret != null && secret.length >= 3 && v is String
        ? v.replaceAll(secret, mask)
        : redact(v);
    return {
      for (final entry in json.entries)
        entry.key: switch (entry.key) {
          final String k when credentialKeys.contains(k.toLowerCase()) =>
            entry.value == null ? null : mask,
          'value' when hideValue && entry.value != null => mask,
          _ => scrub(entry.value),
        },
    };
  }
}
