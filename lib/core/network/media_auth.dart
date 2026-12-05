import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/api_urls.dart';

/// Headers for loading a screenshot / video at [url]: the user's token, but
/// only when [url] is on this app's own server (never sent anywhere else).
Map<String, String> mediaHeaders(String url) {
  final token = TokenStore.instance.current;
  if (token == null || token.isEmpty) return const {};
  if (!ApiUrls.isOwnServer(Uri.tryParse(url))) return const {};
  return {'Authorization': 'Bearer $token'};
}
