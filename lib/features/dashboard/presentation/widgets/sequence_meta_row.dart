import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class SequenceMetaRow extends StatelessWidget {
  final String url;
  final int passedSteps;
  final int failedSteps;

  const SequenceMetaRow({
    super.key,
    required this.url,
    required this.passedSteps,
    required this.failedSteps,
  });

  Widget _metaChip(
    BuildContext context,
    IconData icon,
    String text, {
    bool truncate = false,
  }) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12.sp, color: context.colors.textMuted),
        SizedBox(width: 4.w),
        truncate
            ? Flexible(
                child: Text(
                  text,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: context.colors.textMuted,
                  ),
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: context.colors.textMuted,
                ),
              ),
      ],
    );

    if (truncate) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 180.w), //
        child: child,
      );
    }
    return child;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14.w,
      runSpacing: 4.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _metaChip(context, Icons.link, url, truncate: true),
        _metaChip(
          context,
          Icons.checklist_rtl,
          "${passedSteps}p / ${failedSteps}f",
        ),
      ],
    );
  }
}
