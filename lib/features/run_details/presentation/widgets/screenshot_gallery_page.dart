import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/screenshot_image.dart';

/// One screenshot in the full-screen gallery.
class GalleryShot {
  final String url;
  final String caption;

  const GalleryShot({required this.url, required this.caption});
}

/// Full-screen, zoomable, swipeable screenshots.
class ScreenshotGalleryPage extends StatefulWidget {
  final List<GalleryShot> shots;
  final int initialIndex;

  const ScreenshotGalleryPage({
    super.key,
    required this.shots,
    this.initialIndex = 0,
  });

  static Future<void> open(
    BuildContext context,
    List<GalleryShot> shots, {
    int initialIndex = 0,
  }) {
    if (shots.isEmpty) return Future.value();
    return Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) =>
            ScreenshotGalleryPage(shots: shots, initialIndex: initialIndex),
      ),
    );
  }

  @override
  State<ScreenshotGalleryPage> createState() => _ScreenshotGalleryPageState();
}

class _ScreenshotGalleryPageState extends State<ScreenshotGalleryPage> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shot = widget.shots[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.shots.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => InteractiveViewer(
                maxScale: 5,
                child: Center(
                  child: ScreenshotImage(
                    url: widget.shots[i].url,
                    framed: true,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 8.h,
              start: 8.w,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.close_rounded,
                  semanticLabel: context.tr(LocaleKeys.common_close),
                  size: 24.sp,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom: 16.h,
              child: Column(
                children: [
                  Text(
                    shot.caption,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.sp, color: Colors.white),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    '${_index + 1} / ${widget.shots.length}',
                    style: TextStyle(fontSize: 12.sp, color: Colors.white70),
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
