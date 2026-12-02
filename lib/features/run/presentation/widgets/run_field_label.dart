import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Small label above a field, with optional muted suffix ("optional").
class RunFieldLabel extends StatelessWidget {
  final String text;
  final String? suffix;
  final Widget? trailing;

  const RunFieldLabel(this.text, {super.key, this.suffix, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          if (suffix != null) ...[
            SizedBox(width: 6.w),
            Text(
              suffix!,
              style: TextStyle(fontSize: 12.sp, color: c.textMuted),
            ),
          ],
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}
