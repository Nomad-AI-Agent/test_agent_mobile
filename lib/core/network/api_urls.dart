import 'package:flutter/foundation.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';

/// Safe URLs to the app's server, built from [ApiConst.baseUrl] (which stays
/// per-environment config). Ids are encoded into the path, and media URLs
/// that come from run data must point at this server.
abstract final class ApiUrls {
  static Uri get _root => Uri.parse(ApiConst.serverRoot);

  /// [base] (default the server root) with [segments] appended, each one
  /// encoded (an id can't change the path, e.g. with `/` or `..`).
  static String _at(List<String> segments, {String? base}) {
    final root = Uri.parse(base ?? ApiConst.serverRoot);
    return root
        .replace(
          pathSegments: [
            ...root.pathSegments.where((s) => s.isNotEmpty),
            ...segments,
          ],
        )
        .toString();
  }

  /// Whether [uri] is on this app's own server (same scheme, host and port).
  /// Only those get the user's token, and only those are loaded as media.
  static bool isOwnServer(Uri? uri) {
    final root = _root;
    return uri != null &&
        uri.scheme == root.scheme &&
        uri.host == root.host &&
        uri.port == root.port;
  }

  static String runStream(String runId) =>
      _at(['runs', runId, 'stream'], base: ApiConst.baseUrl);

  static String? screenshot(String runId, String? screenshot) {
    if (screenshot == null || screenshot.isEmpty) return null;
    if (RegExp(r'^https?://', caseSensitive: false).hasMatch(screenshot)) {
      return isOwnServer(Uri.tryParse(screenshot)) ? screenshot : null;
    }
    final parts = screenshot.split('/');
    if (parts.any((p) => p.isEmpty || p == '.' || p == '..')) return null;
    return _at(['screenshot', runId, ...parts]);
  }

  static String video(String runId) => _at(['video', runId]);

  static void checkReleaseConfig() {
    if (kReleaseMode && Uri.parse(ApiConst.baseUrl).scheme != 'https') {
      throw StateError('API_BASE_URL must use https in release builds.');
    }
  }
}
