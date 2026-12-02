import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Rounded tile with the project's first letter.
class ProjectMonogram extends StatelessWidget {
  final String name;
  final double size;

  const ProjectMonogram({super.key, required this.name, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: size.w,
      height: size.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular((size * 0.32).r),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: (size / 2).sp,
          fontWeight: FontWeight.w600,
          color: c.onSurface,
        ),
      ),
    );
  }
}
