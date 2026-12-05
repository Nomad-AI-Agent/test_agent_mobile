import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/screenshot_image.dart';

/// "Watch the recording" card with the first screenshot as poster.
class RecordingCard extends StatelessWidget {
  final String? posterUrl;
  final VoidCallback onPlay;

  const RecordingCard({
    super.key,
    required this.posterUrl,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onPlay,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (posterUrl != null)
                    ScreenshotImage(
                      url: posterUrl!,
                      fit: BoxFit.cover,
                      decodeWidth: 400,
                    )
                  else
                    ColoredBox(color: c.surfaceContainerHighest),
                  ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
                  Center(
                    child: Container(
                      width: 58.w,
                      height: 58.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 34.sp,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Row(
                children: [
                  Icon(
                    Icons.videocam_outlined,
                    size: 18.sp,
                    color: c.textPrimary,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      context.tr(LocaleKeys.runDetails_recording_watch),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20.sp,
                    color: c.textMuted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
