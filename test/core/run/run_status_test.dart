import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/shared/runs/data/mapper/run_to_sequence_mapper.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/sequence_item.dart';

LatestRunModel run(String status, {bool? canceled, bool? paused}) =>
    LatestRunModel(
      id: 'r1',
      url: 'https://example.com',
      story: 'story',
      createdAt: 0,
      overallStatus: status,
      canceled: canceled,
      paused: paused,
      totalDurationMs: 0,
    );

void main() {
  test('parse maps wire values and is case-insensitive', () {
    expect(RunStatus.parse('pass'), RunStatus.pass);
    expect(RunStatus.parse('PAUSE_REQUESTED'), RunStatus.pauseRequested);
    expect(RunStatus.parse('something-new'), RunStatus.unknown);
    expect(RunStatus.parse(null), RunStatus.unknown);
  });

  test('canceled and paused flags override overall_status', () {
    expect(run('running', canceled: true).effectiveStatus, RunStatus.canceled);
    expect(run('running', paused: true).effectiveStatus, RunStatus.paused);
    expect(run('resuming', paused: true).effectiveStatus, RunStatus.resuming);
  });

  test('active / polling rules', () {
    expect(run('running').isActive, isTrue);
    expect(run('pass').isActive, isFalse);
    expect(run('running', paused: true).isActive, isFalse);
    expect(run('pause_requested').needsPolling, isTrue);
    expect(run('running').needsPolling, isFalse);
  });

  test('unfinished or unknown runs are not shown as failures', () {
    expect(run('running').toSequenceItem().status, SequenceStatus.running);
    expect(run('mystery').toSequenceItem().status, SequenceStatus.running);
    expect(run('fail').toSequenceItem().status, SequenceStatus.fail);
  });
}
