import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Pinned bottom bar with the "Launch run" button and a hint when disabled.
class LaunchBar extends StatelessWidget {
  final bool canSubmit;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  /// Starting a run needs the server: disabled (with a hint) while offline.
  final bool isOffline;

  const LaunchBar({
    super.key,
    required this.canSubmit,
    required this.isSubmitting,
    required this.onSubmit,
    this.isOffline = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = canSubmit && !isOffline;
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 10.h),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isSubmitting
                  ? 'Starting your run…'
                  : isOffline
                  ? "You're offline. Connect to start a run."
                  : canSubmit
                  ? 'Ready when you are.'
                  : 'Add a user story to launch.',
              style: TextStyle(
                fontSize: 12.sp,
                color: isOffline ? c.warn : c.textMuted,
              ),
            ),
          ),
          SizedBox(
            height: 48.h,
            child: ElevatedButton(
              onPressed: enabled ? onSubmit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: c.surface,
                disabledBackgroundColor: c.outlineVariant,
                disabledForegroundColor: c.textMuted,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                shape: const StadiumBorder(),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isSubmitting
                    ? SizedBox(
                        key: const ValueKey('loading'),
                        width: 18.w,
                        height: 18.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.surface,
                        ),
                      )
                    : Row(
                        key: const ValueKey('label'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Launch run',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(Icons.rocket_launch_rounded, size: 18.sp),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
