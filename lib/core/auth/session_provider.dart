import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SessionEnd { expired, signedOut }

/// The signed-in session.
///
/// [epoch] changes on every sign-in / sign-out, so user-data providers that
/// watch it reload for the new user. [ended] says why the last session ended.
class Session {
  final int epoch;
  final SessionEnd? ended;

  const Session({this.epoch = 0, this.ended});
}

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() => const Session();

  void signedIn() => state = Session(epoch: state.epoch + 1);

  void expired() =>
      state = Session(epoch: state.epoch + 1, ended: SessionEnd.expired);

  void signedOut() =>
      state = Session(epoch: state.epoch + 1, ended: SessionEnd.signedOut);
}

final sessionProvider = NotifierProvider<SessionNotifier, Session>(
  SessionNotifier.new,
);

/// Watch this in providers that load the signed-in user's data.
final sessionEpochProvider = Provider<int>(
  (ref) => ref.watch(sessionProvider.select((s) => s.epoch)),
);
