import 'dart:ui' show lerpDouble;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/search/app_search_field.dart';

/// Opens an [AppSearchField] under a screen header: the space eases open
/// while the bar grows out of the header's search button (which sits at
/// the end edge: right, or left in RTL). Closing plays it in reverse.
///
/// The field is built only while open, so reopening starts empty.
class CollapsibleSearch extends StatefulWidget {
  final bool isOpen;
  final String hint;
  final ValueChanged<String> onChanged;

  const CollapsibleSearch({
    super.key,
    required this.isOpen,
    required this.hint,
    required this.onChanged,
  });

  @override
  State<CollapsibleSearch> createState() => _CollapsibleSearchState();
}

class _CollapsibleSearchState extends State<CollapsibleSearch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
    reverseDuration: const Duration(milliseconds: 300),
    value: widget.isOpen ? 1 : 0,
  )..addStatusListener((_) => setState(() {}));

  // Height opens first, the bar's reveal overlaps and finishes last.
  late final Animation<double> _height = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.55, curve: Curves.easeOutCubic),
    reverseCurve: const Interval(0.35, 1, curve: Curves.easeInCubic),
  );
  late final Animation<double> _reveal = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.1, 1, curve: Curves.easeOutQuint),
    reverseCurve: const Interval(0, 0.8, curve: Curves.easeInCubic),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.4, curve: Curves.easeOut),
  );

  @override
  void didUpdateWidget(CollapsibleSearch old) {
    super.didUpdateWidget(old);
    if (widget.isOpen == old.isOpen) return;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = widget.isOpen ? 1 : 0;
    } else if (widget.isOpen) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isDismissed) {
      return const SizedBox(width: double.infinity);
    }
    return SizeTransition(
      sizeFactor: _height,
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(top: 14.h),
        child: FadeTransition(
          opacity: _fade,
          child: AnimatedBuilder(
            animation: _reveal,
            builder: (context, child) => ClipPath(
              clipper: _RevealFromEnd(
                _reveal.value,
                minWidth: 40.w,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              child: child,
            ),
            child: AppSearchField(
              hint: widget.hint,
              onChanged: widget.onChanged,
              autofocus: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// A pill anchored to the end edge (right, or left when [rtl]), [progress] of the way from
/// [minWidth] wide to full width; no clipping once fully open.
class _RevealFromEnd extends CustomClipper<Path> {
  final double progress;
  final double minWidth;
  final bool rtl;

  const _RevealFromEnd(
    this.progress, {
    required this.minWidth,
    required this.rtl,
  });

  @override
  Path getClip(Size size) {
    if (progress >= 1) {
      return Path()..addRect((Offset.zero & size).inflate(8));
    }
    final width = lerpDouble(minWidth, size.width, progress)!;
    final rect = rtl
        ? Rect.fromLTRB(0, 0, width, size.height)
        : Rect.fromLTRB(size.width - width, 0, size.width, size.height);
    return Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(size.height)));
  }

  @override
  bool shouldReclip(_RevealFromEnd old) =>
      old.progress != progress || old.minWidth != minWidth || old.rtl != rtl;
}
