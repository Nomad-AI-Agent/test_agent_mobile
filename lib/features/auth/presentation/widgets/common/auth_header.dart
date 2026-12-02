import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Small uppercase label, large serif title and a short description.
class AuthHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String description;

  const AuthHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: c.textMuted,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 32.sp,
            height: 1.1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            color: c.onSurface,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          description,
          style: TextStyle(
            fontSize: 15.sp,
            height: 1.5,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}
