import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "4 projects · 37 runs" line above the list.
class ProjectsSummary extends StatelessWidget {
  final int projects;
  final int runs;

  const ProjectsSummary({
    super.key,
    required this.projects,
    required this.runs,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: c.textMuted),
        SizedBox(width: 5.w),
        Text(
          text,
          style: TextStyle(fontSize: 13.sp, color: c.textSecondary),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          item(
            Icons.folder_outlined,
            '$projects project${projects == 1 ? '' : 's'}',
          ),
          SizedBox(width: 16.w),
          item(Icons.bolt_rounded, '$runs run${runs == 1 ? '' : 's'}'),
        ],
      ),
    );
  }
}
