import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/sequence_item.dart';

/// Colors, icon and label for a run status, from the theme palette.
class SequenceStatusStyle {
  final Color color;
  final Color background;
  final IconData icon;
  final String label;

  const SequenceStatusStyle._(
    this.color,
    this.background,
    this.icon,
    this.label,
  );

  factory SequenceStatusStyle.of(BuildContext context, SequenceStatus status) {
    final c = context.colors;
    return switch (status) {
      SequenceStatus.pass => SequenceStatusStyle._(
        c.pass,
        c.passDim,
        Icons.check_rounded,
        'PASS',
      ),
      SequenceStatus.fail => SequenceStatusStyle._(
        c.fail,
        c.failDim,
        Icons.close_rounded,
        'FAIL',
      ),
      SequenceStatus.canceled => SequenceStatusStyle._(
        c.warn,
        c.warnDim,
        Icons.block_rounded,
        'CANCELED',
      ),
    };
  }
}
