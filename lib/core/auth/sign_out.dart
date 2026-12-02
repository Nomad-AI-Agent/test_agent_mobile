import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/network_providers.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';

/// Signs the user out: tells the server (best effort), forgets the token and
/// ends the session. The app root then clears cached data and shows login.
class SignOut {
  SignOut({required this.dio, required this.tokenStore, required this.session});

  final Dio dio;
  final TokenStore tokenStore;
  final SessionNotifier session;

  Future<void> call() async {
    try {
      await dio.post<void>(ApiConst.logout);
    } catch (_) {
      // Offline or token already invalid: signing out locally is enough.
    }
    await tokenStore.clear();
    session.signedOut();
  }
}

final signOutProvider = Provider<SignOut>(
  (ref) => SignOut(
    dio: ref.watch(dioProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    session: ref.read(sessionProvider.notifier),
  ),
);
