import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Row of small icon + text facts (time, duration, steps).
class SequenceMetaRow extends StatelessWidget {
  final List<(IconData, String)> items;

  const SequenceMetaRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: 12.w,
      runSpacing: 4.h,
      children: [
        for (final (icon, text) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12.sp, color: c.textMuted),
              SizedBox(width: 4.w),
              Text(
                text,
                style: TextStyle(fontSize: 11.sp, color: c.textMuted),
              ),
            ],
          ),
      ],
    );
  }
}
