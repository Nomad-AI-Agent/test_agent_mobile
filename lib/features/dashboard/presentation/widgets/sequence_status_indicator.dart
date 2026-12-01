import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class SequenceStatusIndicator extends StatelessWidget {
  final SequenceStatus status;

  const SequenceStatusIndicator({super.key, required this.status});

  Color _colorFor(BuildContext context, SequenceStatus status) {
    switch (status) {
      case SequenceStatus.pass:
        return context.colors.pass;
      case SequenceStatus.fail:
        return context.colors.fail;
      case SequenceStatus.canceled:
        return context.colors.warn;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4.w,
      decoration: BoxDecoration(
        color: _colorFor(context, status),
        borderRadius: BorderRadius.circular(20.r),
      ),
    );
  }
}
