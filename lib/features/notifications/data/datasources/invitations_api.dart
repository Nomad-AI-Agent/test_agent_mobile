import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';

part 'invitations_api.g.dart';

/// Project invitation endpoints (proposed; see README "Notifications").
@RestApi()
abstract class InvitationsApi {
  factory InvitationsApi(Dio dio, {String baseUrl}) = _InvitationsApi;

  @POST(ApiConst.invitationAccept)
  Future<void> accept(@Path('id') String invitationId);

  @POST(ApiConst.invitationDecline)
  Future<void> decline(@Path('id') String invitationId);
}
