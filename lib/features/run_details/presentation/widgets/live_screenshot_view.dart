import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/screenshot_image.dart';

/// Big "what the agent sees" frame showing the latest screenshot. While the
/// run is live it swaps to each new screenshot as steps arrive.
class LiveScreenshotView extends StatelessWidget {
  final String? url;
  final String caption;
  final bool isLive;
  final VoidCallback? onTap;

  const LiveScreenshotView({
    super.key,
    required this.url,
    required this.caption,
    required this.isLive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: url == null ? null : onTap,
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: c.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Browser-style bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
              child: Row(
                children: [
                  for (final dot in [c.fail, c.warn, c.pass]) ...[
                    Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 4.w),
                  ],
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.sp, color: c.textMuted),
                    ),
                  ),
                  if (url != null)
                    Icon(
                      Icons.open_in_full_rounded,
                      size: 14.sp,
                      color: c.textMuted,
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: c.outlineVariant),
            AspectRatio(
              aspectRatio: 16 / 10,
              child: ColoredBox(
                color: c.surface,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: url == null
                      ? _Placeholder(
                          key: const ValueKey('empty'),
                          isLive: isLive,
                        )
                      : ScreenshotImage(
                          key: ValueKey(url),
                          url: url!,
                          decodeWidth: 400,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final bool isLive;

  const _Placeholder({super.key, required this.isLive});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isLive) ...[
            Icon(
              Icons.image_not_supported_outlined,
              size: 28.sp,
              color: c.textMuted,
            ),
            SizedBox(height: 10.h),
          ],
          Text(
            context.tr(
              isLive
                  ? LocaleKeys.runDetails_screenshot_waiting
                  : LocaleKeys.runDetails_screenshot_none,
            ),
            style: TextStyle(fontSize: 12.sp, color: c.textMuted),
          ),
        ],
      ),
    );
    if (!isLive) return label;
    // Waiting for the first screenshot: the frame shimmers under the text.
    return Stack(
      fit: StackFit.expand,
      children: [
        const Shimmer(
          child: ShimmerArea(child: Bone(height: double.infinity, radius: 0)),
        ),
        label,
      ],
    );
  }
}
