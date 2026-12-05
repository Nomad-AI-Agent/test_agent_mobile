import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';

void main() {
  test(
    'a finished run reloads the run screens once, however it is noticed',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final revision = container.read(runsRevisionProvider.notifier);

      revision.runFinished('r1'); // live run screen
      revision.runFinished('r1'); // background checker
      revision.runFinished('r1'); // backend push
      expect(container.read(runsRevisionProvider), 1);

      revision.runFinished('r2');
      expect(container.read(runsRevisionProvider), 2);

      revision.bump(); // a run was started
      expect(container.read(runsRevisionProvider), 3);
    },
  );
}
