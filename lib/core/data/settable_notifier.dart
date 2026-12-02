import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';

/// A provider holding one value the UI sets directly (search text, filters…).
/// Replaces Riverpod's legacy `StateProvider`. Resets to its initial value
/// when a new session starts (selections are per user).
class SettableNotifier<T> extends Notifier<T> {
  SettableNotifier(this._initial);

  final T _initial;

  @override
  T build() {
    ref.watch(sessionEpochProvider);
    return _initial;
  }

  void set(T value) => state = value;
}
