import 'package:test_agent_mobile/core/network/errors/api_error_handler.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/runs_api.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';

/// Start a run, load one run, and pause / resume / cancel it.
/// Failures are thrown as [ApiException] carrying the server's reason.
class RunControlDataSource {
  final RunsApi api;

  RunControlDataSource({required this.api});

  /// POST /runs. Sends either `url` or `targets` (never both), like the
  /// website. Returns the new run id.
  Future<String> createRun({
    required String story,
    String? url,
    List<({String url, String? role})> targets = const [],
    String? projectId,
    bool headless = true,
  }) => _guard(() async {
    final body = <String, dynamic>{
      'story': story,
      'headless': headless,
      if (targets.isNotEmpty)
        'targets': [
          for (final t in targets)
            {'url': t.url, 'role': (t.role?.isEmpty ?? true) ? null : t.role},
        ]
      else
        'url': url,
      if (projectId != null && projectId.isNotEmpty) 'project_id': projectId,
    };
    final res = await api.createRun(body);
    return res.runId;
  });

  Future<LatestRunModel> getRun(String id) => _guard(() => api.getRun(id));

  Future<void> pause(String id) =>
      _guard(() => api.pauseRun(id, {'reason': 'Paused by user'}));

  Future<void> resume(String id) => _guard(() => api.resumeRun(id));

  Future<void> submitInput(String id, String value) =>
      _guard(() => api.submitInput(id, {'value': value}));

  Future<void> cancel(String id) => _guard(
    () => api.cancelRun(id, {'reason': 'Stopped by user from the mobile app'}),
  );

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(ApiErrorHandler.handle(e));
    }
  }
}
