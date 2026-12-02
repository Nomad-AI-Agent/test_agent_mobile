import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/sequence_status_style.dart';

/// Rounded square with the status glyph (check / cross / block).
class SequenceStatusIcon extends StatelessWidget {
  final SequenceStatus status;

  const SequenceStatusIcon({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final style = SequenceStatusStyle.of(context, status);
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(style.icon, size: 20.sp, color: style.color),
    );
  }
}
