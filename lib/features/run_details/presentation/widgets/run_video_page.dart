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
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onUpdate);
    _controller
        .initialize()
        .then((_) {
          if (mounted) {
            setState(() {});
            _controller.play();
          }
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  void _onUpdate() {
    if (_controller.value.hasError && !_failed) {
      setState(() => _failed = true);
    } else if (mounted) {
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
            'Recording not available',
            style: TextStyle(fontSize: 15.sp, color: Colors.white),
          ),
          SizedBox(height: 4.h),
          Text(
            "It may still be processing, or this run wasn't recorded.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: Colors.white60),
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
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.close_rounded,
                  size: 24.sp,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(child: Center(child: body)),
            if (v.isInitialized && !_failed)
              Padding(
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
