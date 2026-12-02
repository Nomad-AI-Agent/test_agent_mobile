import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

/// Rounded tile with the project's first letter.
class ProjectMonogram extends StatelessWidget {
  final String name;

  const ProjectMonogram({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: 44.w,
      height: 44.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 22.sp,
          fontWeight: FontWeight.w600,
          color: c.onSurface,
        ),
      ),
    );
  }
}
