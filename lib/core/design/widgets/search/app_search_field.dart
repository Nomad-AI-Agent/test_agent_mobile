import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// The app's single search input style, used by History and Projects.
///
/// A soft pill at rest; on focus it brightens with a ring and the search icon
/// takes the accent color. A clear (×) button pops in while it has text.
///
/// As the user types, a line beneath the bar lights up and a highlight
/// runs along it from start to end, again and again. Shortly after typing
/// stops, the current run finishes and the line fades away.
class AppSearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final String initialValue;
  final bool autofocus;

  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initialValue = '',
    this.autofocus = false,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField>
    with TickerProviderStateMixin {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  final FocusNode _focus = FocusNode();

  /// Shows (1) and hides (0) the line.
  late final AnimationController _visible = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 260),
  );

  /// One run of the highlight from start (0) to end (1).
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _runCurve = CurvedAnimation(
    parent: _run,
    curve: Curves.easeInOutCubic,
  );

  /// How long after the last keystroke the line keeps running.
  static const _idle = Duration(milliseconds: 600);
  Timer? _idleTimer;

  static const _duration = Duration(milliseconds: 220);

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!_focus.hasFocus) _stopRunning();
    setState(() {});
  }

  /// Called on every edit: (re)starts the runs and pushes back the stop.
  void _onTyping() {
    if (MediaQuery.of(context).disableAnimations) return;
    _idleTimer?.cancel();
    _idleTimer = Timer(_idle, _finishRunning);
    _visible.forward();
    if (!_run.isAnimating) _run.repeat();
  }

  /// Lets the current run reach the end, then fades the line out.
  void _finishRunning() {
    _run.animateTo(1).whenCompleteOrCancel(() {
      // Typing again restarted the runs; leave the line showing.
      if (!mounted || _idleTimer?.isActive == true) return;
      _visible.reverse();
    });
  }

  void _stopRunning() {
    _idleTimer?.cancel();
    _run.stop();
    _visible.reverse();
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _controller.dispose();
    _focus.dispose();
    _visible.dispose();
    _run.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    _onTyping();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final focused = _focus.hasFocus;
    final hasText = _controller.text.isNotEmpty;

    final bar = AnimatedContainer(
      duration: _duration,
      curve: Curves.easeOutCubic,
      height: 48.h,
      decoration: ShapeDecoration(
        color: focused ? c.surfaceContainerLowest : c.surfaceContainerLow,
        shape: StadiumBorder(
          side: BorderSide(
            color: focused
                ? c.primary
                : c.outlineVariant.withValues(alpha: 0.5),
            width: focused ? 1.5 : 1,
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 16.w),
          TweenAnimationBuilder<Color?>(
            duration: _duration,
            tween: ColorTween(end: focused ? c.primary : c.textMuted),
            builder: (context, color, _) =>
                Icon(Icons.search_rounded, size: 20.sp, color: color),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                widget.onChanged(value);
                _onTyping();
                setState(() {}); // toggle the clear button
              },
              cursorColor: c.primary,
              style: TextStyle(fontSize: 14.sp, color: c.textPrimary),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(fontSize: 14.sp, color: c.textMuted),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: _duration,
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: a, child: child),
            ),
            child: hasText
                ? Padding(
                    key: const ValueKey('clear'),
                    padding: EdgeInsetsDirectional.only(end: 8.w),
                    child: Tooltip(
                      message: context.tr(LocaleKeys.common_clear),
                      child: Material(
                        color: c.surfaceContainerHighest,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _clear,
                          child: SizedBox(
                            width: 28.w,
                            height: 28.w,
                            child: Icon(
                              Icons.close_rounded,
                              size: 16.sp,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : SizedBox(key: const ValueKey('none'), width: 16.w),
          ),
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        bar,
        SizedBox(height: 6.h),
        // Sits under the bar's straight edge, clear of its rounded ends.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w),
          child: SizedBox(
            height: 2,
            width: double.infinity,
            child: CustomPaint(
              painter: _TypingLinePainter(
                visible: _visible,
                run: _runCurve,
                rtl: Directionality.of(context) == TextDirection.rtl,
                track: c.outlineVariant.withValues(alpha: 0.45),
                glow: c.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A faint track with a highlight running across it from start to end
/// ([run] 0 → 1), both faded by [visible].
class _TypingLinePainter extends CustomPainter {
  final Animation<double> visible;
  final Animation<double> run;
  final bool rtl;
  final Color track;
  final Color glow;

  _TypingLinePainter({
    required this.visible,
    required this.run,
    required this.rtl,
    required this.track,
    required this.glow,
  }) : super(repaint: Listenable.merge([visible, run]));

  @override
  void paint(Canvas canvas, Size size) {
    final o = visible.value;
    if (o <= 0) return;

    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height),
    );
    canvas.drawRRect(
      shape,
      Paint()..color = track.withValues(alpha: track.a * o),
    );

    // The highlight enters fully past the start and leaves fully past the
    // end, so each run sweeps the whole line; the line clips it.
    final segment = size.width * 0.4;
    final p = rtl ? 1 - run.value : run.value;
    final x = -segment + (size.width + segment) * p;
    final highlight = Rect.fromLTWH(x, 0, segment, size.height);
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        highlight,
        Paint()
          ..shader = LinearGradient(
            colors: [
              glow.withValues(alpha: 0),
              glow.withValues(alpha: o),
              glow.withValues(alpha: 0),
            ],
          ).createShader(highlight),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TypingLinePainter old) =>
      old.visible != visible ||
      old.run != run ||
      old.rtl != rtl ||
      old.track != track ||
      old.glow != glow;
}
