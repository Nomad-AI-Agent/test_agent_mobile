import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/run_input_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/notification_deep_link.dart';

class FakeTokens extends TokenStore {
  FakeTokens(this.token);
  final String? token;
  @override
  Future<String?> read() async => token;
}

/// Answers every request with [status] and records what was sent.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.status);
  final int status;
  RequestOptions? last;
  Object? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    body = options.data;
    if (status < 0) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'status': 'ok'}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<(InputReplyOutcome, FakeServer)> send(
  int status, {
  String value = '123456',
  String? token = 'tkn',
}) async {
  final server = FakeServer(status);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api'))
    ..httpClientAdapter = server;
  final outcome = await RunInputNotification.send(
    'run 1',
    value,
    tokens: FakeTokens(token),
    dio: dio,
  );
  return (outcome, server);
}

void main() {
  group('answering from the notification', () {
    test('sends the value to the run with the saved token', () async {
      final (outcome, server) = await send(200);
      expect(outcome, InputReplyOutcome.sent);
      expect(server.last!.path, '/runs/run%201/input');
      expect(server.last!.headers['Authorization'], 'Bearer tkn');
      expect(server.body, {'value': '123456'});
    });

    test('Skip sends an empty value', () async {
      final (outcome, server) = await send(200, value: '');
      expect(outcome, InputReplyOutcome.skipped);
      expect(server.body, {'value': ''});
    });

    test('400: the question was already answered', () async {
      expect((await send(400)).$1, InputReplyOutcome.alreadyAnswered);
    });

    test('401 or no saved token: needs sign-in', () async {
      expect((await send(401)).$1, InputReplyOutcome.signedOut);
      final (outcome, server) = await send(200, token: null);
      expect(outcome, InputReplyOutcome.signedOut);
      expect(server.last, isNull); // nothing sent
    });

    test('offline / server error: failed (the question stays)', () async {
      expect((await send(-1)).$1, InputReplyOutcome.failed);
      expect((await send(500)).$1, InputReplyOutcome.failed);
    });

    test('only Reply and Skip are answers; a tap opens the app', () {
      NotificationResponse r(String? action) => NotificationResponse(
        notificationResponseType: action == null
            ? NotificationResponseType.selectedNotification
            : NotificationResponseType.selectedNotificationAction,
        actionId: action,
      );
      expect(RunInputNotification.isAnswer(r('reply')), isTrue);
      expect(RunInputNotification.isAnswer(r('skip')), isTrue);
      expect(RunInputNotification.isAnswer(r('open')), isFalse);
      expect(RunInputNotification.isAnswer(r(null)), isFalse);
    });
  });

  group('a data-only run_input push', () {
    const message = RemoteMessage(
      data: {'type': 'run_input', 'run_id': 'r1', 'prompt': 'Enter the OTP'},
    );

    test('becomes a "needs your input" entry for that run', () {
      final n = message.toAppNotification();
      expect(n.type, NotificationType.runInput);
      expect(n.id, 'run_input:r1');
      expect(n.title, 'Nomad needs your input');
      expect(n.body, 'Enter the OTP');
    });

    test('tapping it opens the run', () {
      expect(deepLinkFor(message.toAppNotification()), '/run/r1');
    });
  });
}
