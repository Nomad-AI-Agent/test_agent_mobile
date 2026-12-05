import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/network/media_auth.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Network screenshot with loading and "unavailable" states. Sent with the
/// user's token (only to our own server). A failed load can be retried by
/// tapping it.
class ScreenshotImage extends StatefulWidget {
  final String url;
  final BoxFit fit;

  /// Width (logical px) the image is shown at. When set, the image is
  /// decoded at that size instead of full resolution (saves memory for
  /// thumbnails). Leave null where the user can zoom in.
  final double? decodeWidth;

  /// While loading, show a rounded 16:10 box (a screenshot's shape) instead
  /// of filling the whole space: for where the image sits on its own, like
  /// the full-screen gallery.
  final bool framed;

  const ScreenshotImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.decodeWidth,
    this.framed = false,
  });

  @override
  State<ScreenshotImage> createState() => _ScreenshotImageState();
}

class _ScreenshotImageState extends State<ScreenshotImage> {
  /// Bumped by "retry": a new image widget loads the URL again.
  int _attempt = 0;

  void _retry() {
    // Forget the failed load so the next one goes to the network.
    PaintingBinding.instance.imageCache.evict(NetworkImage(widget.url));
    setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeWidth = widget.decodeWidth;
    return Image.network(
      widget.url,
      key: ValueKey(_attempt),
      headers: mediaHeaders(widget.url),
      fit: widget.fit,
      cacheWidth: decodeWidth == null ? null : (decodeWidth * dpr).round(),
      gaplessPlayback: true, // keep the previous frame while the next loads
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : widget.framed
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Shimmer(
                  child: ShimmerArea(
                    child: Bone(height: double.infinity, radius: 16.r),
                  ),
                ),
              ),
            )
          : const Shimmer(
              child: ShimmerArea(
                child: Bone(height: double.infinity, radius: 0),
              ),
            ),
      errorBuilder: (context, error, stack) => Semantics(
        button: true,
        label: context.tr(LocaleKeys.runDetails_screenshot_retry),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _retry,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded, size: 28.sp, color: c.textMuted),
                SizedBox(height: 6.h),
                Text(
                  context.tr(LocaleKeys.runDetails_screenshot_unavailable),
                  style: TextStyle(fontSize: 12.sp, color: c.textMuted),
                ),
                Text(
                  context.tr(LocaleKeys.runDetails_screenshot_retry),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
