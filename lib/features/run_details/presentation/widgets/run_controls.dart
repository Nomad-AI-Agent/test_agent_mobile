import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run_details/domain/run_session_state.dart';

/// Pause / Resume / Stop buttons for an active or paused run.
class RunControls extends StatelessWidget {
  final bool canPause;
  final bool canResume;
  final bool canCancel;
  final RunAction? busy;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;

  const RunControls({
    super.key,
    required this.canPause,
    required this.canResume,
    required this.canCancel,
    required this.busy,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget button({
      required String label,
      required IconData icon,
      required VoidCallback onTap,
      required RunAction action,
      bool danger = false,
    }) {
      final loading = busy == action;
      final fg = danger ? c.fail : c.textPrimary;
      return Expanded(
        child: SizedBox(
          height: 46.h,
          child: OutlinedButton(
            onPressed: busy == null ? onTap : null,
            style: OutlinedButton.styleFrom(
              shape: const StadiumBorder(),
              backgroundColor: danger ? c.failDim : c.surfaceContainerLow,
              side: BorderSide(
                color: danger
                    ? c.fail.withValues(alpha: 0.4)
                    : c.outlineVariant,
                width: 1.5,
              ),
            ),
            child: loading
                ? SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 18.sp, color: fg),
                      SizedBox(width: 6.w),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    final buttons = <Widget>[
      if (canResume)
        button(
          label: context.tr(LocaleKeys.runDetails_controls_resume),
          icon: Icons.play_arrow_rounded,
          onTap: onResume,
          action: RunAction.resume,
        ),
      if (canPause)
        button(
          label: context.tr(LocaleKeys.runDetails_controls_pause),
          icon: Icons.pause_rounded,
          onTap: onPause,
          action: RunAction.pause,
        ),
      if (canCancel)
        button(
          label: context.tr(LocaleKeys.runDetails_controls_stop),
          icon: Icons.stop_rounded,
          onTap: onCancel,
          action: RunAction.cancel,
          danger: true,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) SizedBox(width: 10.w),
          buttons[i],
        ],
      ],
    );
  }
}
