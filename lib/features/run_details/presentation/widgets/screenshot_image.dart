import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Network screenshot with loading and "unavailable" states.
class ScreenshotImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  /// Width (logical px) the image is shown at. When set, the image is
  /// decoded at that size instead of full resolution (saves memory for
  /// thumbnails). Leave null where the user can zoom in.
  final double? decodeWidth;

  const ScreenshotImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.decodeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.network(
      url,
      fit: fit,
      cacheWidth: decodeWidth == null ? null : (decodeWidth! * dpr).round(),
      gaplessPlayback: true, // keep the previous frame while the next loads
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Center(
              child: SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.textMuted,
                ),
              ),
            ),
      errorBuilder: (context, error, stack) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, size: 28.sp, color: c.textMuted),
            SizedBox(height: 6.h),
            Text(
              context.tr(LocaleKeys.runDetails_screenshot_unavailable),
              style: TextStyle(fontSize: 12.sp, color: c.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
