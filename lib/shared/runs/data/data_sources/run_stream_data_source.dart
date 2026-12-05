import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:test_agent_mobile/core/network/api_urls.dart';

/// Listens to a run's live events: GET /runs/{id}/stream (Server-Sent Events).
///
/// Each event is a `data:` JSON payload with a `type` field
/// (`step`, `paused`, `resumed`, `cancel_requested`, `pause_requested`,
/// `finished`, `error`, `done`).
class RunStreamDataSource {
  /// [dio] is the app's streaming client (`streamDioProvider`): it adds the
  /// token and ends the session on a 401, like every other request.
  RunStreamDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  /// Live events of [runId]. Cancel the subscription to disconnect.
  Stream<Map<String, dynamic>> events(String runId) {
    final cancelToken = CancelToken();
    StreamSubscription<Map<String, dynamic>>? sub;
    late final StreamController<Map<String, dynamic>> controller;
    controller = StreamController(
      onListen: () {
        sub = _read(runId, cancelToken).listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
      },
      onCancel: () async {
        cancelToken.cancel();
        await sub?.cancel();
      },
    );
    return controller.stream;
  }

  Stream<Map<String, dynamic>> _read(
    String runId,
    CancelToken cancelToken,
  ) async* {
    final response = await _dio.get<ResponseBody>(
      ApiUrls.runStream(runId),
      cancelToken: cancelToken,
      options: Options(
        headers: {'Accept': 'text/event-stream', 'Cache-Control': 'no-cache'},
      ),
    );

    final lines = response.data!.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    final data = StringBuffer();
    await for (final line in lines) {
      if (line.isEmpty) {
        // Blank line = end of one event.
        if (data.isNotEmpty) {
          final event = _decode(data.toString());
          data.clear();
          if (event != null) yield event;
        }
      } else if (line.startsWith('data:')) {
        if (data.isNotEmpty) data.write('\n');
        data.write(line.substring(5).trimLeft());
      }
      // `event:`, `id:`, `retry:` and `:` comment lines are ignored, the same
      // as the website's EventSource.onmessage handler.
    }
    if (data.isNotEmpty) {
      final event = _decode(data.toString());
      if (event != null) yield event;
    }
  }

  Map<String, dynamic>? _decode(String raw) {
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? value : null;
    } catch (_) {
      return null; // ignore keep-alives / malformed chunks
    }
  }
}
