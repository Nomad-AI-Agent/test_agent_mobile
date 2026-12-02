import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/sequence_item.dart';

extension LatestRunModelToSequenceItem on LatestRunModel {
  SequenceItem toSequenceItem() {
    return SequenceItem(
      id: id,
      title: story,
      url: url,
      timestamp: DateTime.fromMillisecondsSinceEpoch(createdAt),
      durationSeconds: totalDurationMs! / 1000,
      passedSteps: passed ?? 0,
      failedSteps: failed ?? 0,
      status: _mapStatus(),
      statusReason: canceled == true ? cancelReason : null,
    );
  }

  SequenceStatus _mapStatus() => switch (effectiveStatus) {
    RunStatus.pass => SequenceStatus.pass,
    RunStatus.fail => SequenceStatus.fail,
    RunStatus.canceled => SequenceStatus.canceled,
    // Not finished yet (or a status this app doesn't know): don't call it a
    // failure.
    _ => SequenceStatus.running,
  };
}
