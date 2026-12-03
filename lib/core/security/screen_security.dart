import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Blocks screenshots, screen recording and the recent-apps preview
/// (Android `FLAG_SECURE`) while at least one holder asks for it. Elsewhere
/// (iOS, tests) it does nothing.
abstract final class ScreenSecurity {
  static const channel = MethodChannel('nomad/screen_security');

  static int _holders = 0;

  /// Asks for a secure screen; call [release] when done. Counted, so two
  /// secret fields on screen don't unlock each other.
  static Future<void> acquire() async {
    _holders++;
    if (_holders == 1) await _call('secure');
  }

  static Future<void> release() async {
    if (_holders == 0) return;
    _holders--;
    if (_holders == 0) await _call('unsecure');
  }

  static Future<void> _call(String method) async {
    try {
      await channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // Not supported on this platform.
    } on PlatformException {
      // Never break the screen over this.
    }
  }

  @visibleForTesting
  static int get holders => _holders;
}

/// Keeps the screen secure (no screenshots) while this widget is shown and
/// [enabled] is true.
class SecureScreen extends StatefulWidget {
  final bool enabled;
  final Widget child;

  const SecureScreen({super.key, required this.enabled, required this.child});

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  bool _holding = false;

  void _sync() {
    if (widget.enabled && !_holding) {
      _holding = true;
      ScreenSecurity.acquire();
    } else if (!widget.enabled && _holding) {
      _holding = false;
      ScreenSecurity.release();
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(SecureScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    if (_holding) ScreenSecurity.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
