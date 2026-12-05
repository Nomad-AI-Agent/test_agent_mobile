import 'package:test_agent_mobile/core/network/media_auth.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Full-screen player for a run's recording.
class RunVideoPage extends StatefulWidget {
  final String url;

  const RunVideoPage({super.key, required this.url});

  static Future<void> open(BuildContext context, String url) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => RunVideoPage(url: url),
        ),
      );

  @override
  State<RunVideoPage> createState() => _RunVideoPageState();
}

class _RunVideoPageState extends State<RunVideoPage> {
  late VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Creates a fresh player for the URL. Also used by "Try again": right
  /// after a run finishes the server may still be preparing the video.
  void _load() {
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
      httpHeaders: mediaHeaders(widget.url),
    )..addListener(_onUpdate);
    final controller = _controller;
    controller
        .initialize()
        .then((_) {
          if (mounted && controller == _controller) {
            setState(() {});
            controller.play();
          }
        })
        .catchError((Object _) {
          if (mounted && controller == _controller) {
            setState(() => _failed = true);
          }
        });
  }

  void _retry() {
    final old = _controller;
    old.removeListener(_onUpdate);
    setState(() {
      _failed = false;
      _load();
    });
    old.dispose();
  }

  void _onUpdate() {
    if (!mounted) return;
    if (_controller.value.hasError && !_failed) {
      setState(() => _failed = true);
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _controller.dispose();
    super.dispose();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final v = _controller.value;
    final Widget body;
    if (_failed) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.videocam_off_outlined, size: 36.sp, color: Colors.white54),
          SizedBox(height: 10.h),
          Text(
            context.tr(LocaleKeys.runDetails_recording_unavailable),
            style: TextStyle(fontSize: 15.sp, color: Colors.white),
          ),
          SizedBox(height: 4.h),
          Text(
            context.tr(LocaleKeys.runDetails_recording_unavailableHint),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: Colors.white60),
          ),
          SizedBox(height: 16.h),
          OutlinedButton.icon(
            onPressed: _retry,
            style: OutlinedButton.styleFrom(
              shape: const StadiumBorder(),
              side: const BorderSide(color: Colors.white38, width: 1.5),
            ),
            icon: Icon(Icons.refresh_rounded, size: 18.sp, color: Colors.white),
            label: Text(
              context.tr(LocaleKeys.common_retry),
              style: TextStyle(fontSize: 13.sp, color: Colors.white),
            ),
          ),
        ],
      );
    } else if (!v.isInitialized) {
      body = const CircularProgressIndicator(color: Colors.white);
    } else {
      body = GestureDetector(
        onTap: () => v.isPlaying ? _controller.pause() : _controller.play(),
        child: AspectRatio(
          aspectRatio: v.aspectRatio,
          child: VideoPlayer(_controller),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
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
            Expanded(child: Center(child: body)),
            if (v.isInitialized && !_failed)
              // Playback controls stay left to right (the scrubber maps
              // touches from the left edge), even in RTL layouts.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8.w, 0, 16.w, 16.h),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => v.isPlaying
                            ? _controller.pause()
                            : _controller.play(),
                        icon: Icon(
                          v.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 28.sp,
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: Colors.white,
                            bufferedColor: Colors.white24,
                            backgroundColor: Colors.white12,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        '${_fmt(v.position)} / ${_fmt(v.duration)}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
