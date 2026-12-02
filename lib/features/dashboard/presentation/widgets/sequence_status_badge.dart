import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/sequence_status_style.dart';

/// Small PASS / FAIL / CANCELED pill.
class SequenceStatusBadge extends StatelessWidget {
  final SequenceStatus status;

  const SequenceStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final style = SequenceStatusStyle.of(context, status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(99.r),
      ),
      child: Text(
        style.label,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: style.color,
        ),
      ),
    );
  }
}
