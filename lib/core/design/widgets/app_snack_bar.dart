import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// What a message is telling the user; picks its icon and accent color.
enum SnackTone { success, error, warning, info }

/// The app's message banner, shown at the top of the screen.
///
/// It needs no [BuildContext], so it can be called after an `await` or from
/// outside a screen. [AppSnackHost] (mounted once in `MaterialApp.builder`)
/// draws it above every route, dialog and sheet.
abstract final class AppSnackBar {
  static final _current = ValueNotifier<_SnackRequest?>(null);

  /// Shows [message], replacing any banner already showing.
  ///
  /// Pass [actionLabel] and [onAction] together for a trailing action
  /// (e.g. "Undo"); tapping it closes the banner first.
  static void show(
    String message, {
    SnackTone tone = SnackTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final hasAction = actionLabel != null && onAction != null;
    _current.value = _SnackRequest(
      message: message,
      tone: tone,
      actionLabel: hasAction ? actionLabel : null,
      onAction: hasAction ? onAction : null,
      duration:
          duration ??
          Duration(
            milliseconds: hasAction || tone == SnackTone.error ? 5000 : 3500,
          ),
    );
  }

  /// Removes the banner that is showing, if any.
  static void hide() => _current.value = null;
}

class _SnackRequest {
  final String message;
  final SnackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;

  _SnackRequest({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
  });
}

/// Hosts [AppSnackBar]'s banner. Mount it once, above the router's content.
class AppSnackHost extends StatelessWidget {
  final Widget child;

  const AppSnackHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<_SnackRequest?>(
            valueListenable: AppSnackBar._current,
            builder: (context, request, _) {
              if (request == null) return const SizedBox.shrink();
              return _TopBanner(
                // A new request gets a fresh banner (and a fresh timer).
                key: ObjectKey(request),
                request: request,
                onDone: () {
                  if (AppSnackBar._current.value == request) {
                    AppSnackBar.hide();
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TopBanner extends StatefulWidget {
  final _SnackRequest request;
  final VoidCallback onDone;

  const _TopBanner({super.key, required this.request, required this.onDone});

  @override
  State<_TopBanner> createState() => _TopBannerState();
}

class _TopBannerState extends State<_TopBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 200),
  );
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, -1.2),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.request.duration, _dismiss);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) _controller.value = 1;
  }

  Future<void> _dismiss() async {
    _timer?.cancel();
    if (!mounted) return;
    if (!MediaQuery.of(context).disableAnimations) {
      await _controller.reverse();
    }
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _controller,
                child: Dismissible(
                  key: ObjectKey(r),
                  direction: DismissDirection.up,
                  onDismissed: (_) {
                    _timer?.cancel();
                    widget.onDone();
                  },
                  child: _BannerCard(
                    message: r.message,
                    tone: r.tone,
                    actionLabel: r.actionLabel,
                    onAction: r.onAction == null
                        ? null
                        : () {
                            AppSnackBar.hide();
                            r.onAction!();
                          },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final String message;
  final SnackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _BannerCard({
    required this.message,
    required this.tone,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (IconData icon, Color accent, Color tint) = switch (tone) {
      SnackTone.success => (Icons.check_rounded, c.pass, c.passDim),
      SnackTone.error => (Icons.error_outline_rounded, c.fail, c.failDim),
      SnackTone.warning => (Icons.warning_amber_rounded, c.warn, c.warnDim),
      SnackTone.info => (
        Icons.info_outline_rounded,
        c.textPrimary,
        c.surfaceContainerHighest,
      ),
    };

    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          decoration: BoxDecoration(
            color: c.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.outlineVariant.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: c.shadow,
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: EdgeInsetsDirectional.fromSTEB(
            12,
            12,
            onAction == null ? 16 : 6,
            12,
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ),
              if (onAction != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: c.textPrimary,
                    backgroundColor: c.surfaceContainerHighest,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(0, 36),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
