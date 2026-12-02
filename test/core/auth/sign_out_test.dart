import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/auth/sign_out.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';

class FakeTokenStore extends TokenStore {
  String? token = 'abc';

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String token) async => this.token = token;

  @override
  Future<bool> clear() async {
    final had = token != null;
    token = null;
    return had;
  }
}

/// Dio whose every request fails, like being offline.
Dio offlineDio() => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        ),
      ),
    ),
  );

class FakeCache implements UserDataCache {
  FakeCache({this.fails = false});
  final bool fails;
  bool cleared = false;

  @override
  Future<void> clear() async {
    if (fails) throw Exception('disk error');
    cleared = true;
  }
}

void main() {
  test('sign-out works offline: token cleared, session ended', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final tokens = FakeTokenStore();

    await SignOut(
      dio: offlineDio(),
      tokenStore: tokens,
      session: container.read(sessionProvider.notifier),
    ).call();

    expect(tokens.token, isNull);
    expect(container.read(sessionProvider).ended, SessionEnd.signedOut);
  });

  test('a failing cache does not stop the others from clearing', () async {
    final first = FakeCache(fails: true);
    final second = FakeCache();

    await clearUserData([first, second]);

    expect(second.cleared, isTrue);
  });
}
