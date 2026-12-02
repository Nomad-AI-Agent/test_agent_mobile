import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/invitations_api.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/repo_impl/notifications_repo_impl.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

class FakeInvitationsApi implements InvitationsApi {
  FakeInvitationsApi({this.fail = false});
  final bool fail;
  final calls = <String>[];

  @override
  Future<void> accept(String invitationId) async =>
      _call('accept $invitationId');

  @override
  Future<void> decline(String invitationId) async =>
      _call('decline $invitationId');

  void _call(String what) {
    calls.add(what);
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(path: '/invitations'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/invitations'),
          statusCode: 404,
          data: {'detail': 'Not Found'},
        ),
      );
    }
  }
}

AppNotification invitation({String id = 'n1'}) => AppNotification(
  id: id,
  type: NotificationType.invitation,
  title: 'Project invitation',
  body: 'Sara invited you to Checkout',
  createdAt: DateTime(2026, 12, 1, 10),
  invitationId: 'inv-1',
  projectName: 'Checkout',
  inviterName: 'Sara',
  invitationStatus: InvitationStatus.pending,
);

Future<(NotificationsRepoImpl, FakeInvitationsApi)> repo({
  bool fail = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final local = NotificationsLocalDataSource(
    await SharedPreferences.getInstance(),
  );
  final api = FakeInvitationsApi(fail: fail);
  return (NotificationsRepoImpl(local: local, invitations: api), api);
}

void main() {
  test('json round-trip keeps every field', () {
    final n = invitation();
    final back = AppNotification.fromJson(n.toJson());
    expect(back.id, n.id);
    expect(back.type, NotificationType.invitation);
    expect(back.invitationId, 'inv-1');
    expect(back.invitationStatus, InvitationStatus.pending);
    expect(back.createdAt, n.createdAt);
  });

  test('push payload becomes a pending invitation', () {
    const message = RemoteMessage(
      messageId: 'm1',
      data: {
        'type': 'invitation',
        'invitation_id': 'inv-9',
        'project_name': 'Checkout',
        'inviter_name': 'Sara',
      },
    );
    final n = message.toAppNotification();
    expect(n.type, NotificationType.invitation);
    expect(n.invitationId, 'inv-9');
    expect(n.isPendingInvitation, isTrue);
    expect(n.body, 'Sara invited you to Checkout');
  });

  test('newest first, markRead and markAllRead', () async {
    final (r, _) = await repo();
    await r.add(invitation(id: 'a'));
    await r.add(invitation(id: 'b'));
    expect((await r.getAll()).map((n) => n.id), ['b', 'a']);

    await r.markRead('a');
    final afterOne = await r.getAll();
    expect(afterOne.firstWhere((n) => n.id == 'a').read, isTrue);
    expect(afterOne.firstWhere((n) => n.id == 'b').read, isFalse);

    await r.markAllRead();
    expect((await r.getAll()).every((n) => n.read), isTrue);
  });

  test('accepting calls the server and records the answer', () async {
    final (r, api) = await repo();
    await r.add(invitation());
    await r.respondToInvitation(invitation(), accept: true);

    expect(api.calls, ['accept inv-1']);
    final saved = (await r.getAll()).single;
    expect(saved.invitationStatus, InvitationStatus.accepted);
    expect(saved.read, isTrue);
  });

  test('a failed answer leaves the invitation pending', () async {
    final (r, _) = await repo(fail: true);
    await r.add(invitation());

    await expectLater(
      r.respondToInvitation(invitation(), accept: false),
      throwsA(isA<ApiException>()),
    );
    expect(
      (await r.getAll()).single.invitationStatus,
      InvitationStatus.pending,
    );
  });
}
