import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class SequenceStatusBadge extends StatelessWidget {
  final SequenceStatus status;

  const SequenceStatusBadge({super.key, required this.status});

  Color _textColor(BuildContext context, SequenceStatus status) {
    switch (status) {
      case SequenceStatus.pass:
        return context.colors.pass;
      case SequenceStatus.fail:
        return context.colors.fail;
      case SequenceStatus.canceled:
        return context.colors.warn;
    }
  }

  Color _bgColor(BuildContext context, SequenceStatus status) {
    switch (status) {
      case SequenceStatus.pass:
        return context.colors.passDim;
      case SequenceStatus.fail:
        return context.colors.failDim;
      case SequenceStatus.canceled:
        return context.colors.warnDim;
    }
  }

  String _label(SequenceStatus status) {
    switch (status) {
      case SequenceStatus.pass:
        return "PASS";
      case SequenceStatus.fail:
        return "FAIL";
      case SequenceStatus.canceled:
        return "CANCELED";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _bgColor(context, status),
        borderRadius: BorderRadius.circular(99.r),
      ),
      child: Text(
        _label(status),
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: _textColor(context, status),
        ),
      ),
    );
  }
}
