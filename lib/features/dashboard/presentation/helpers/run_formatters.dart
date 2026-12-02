/// Small display helpers for run data.
class RunFormatters {
  RunFormatters._();

  /// "just now", "5m ago", "3h ago", "2d ago", or "12 Nov".
  static String timeAgo(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${time.day} ${months[time.month - 1]}';
  }

  /// "42s", "1m 12s", "1h 03m".
  static String duration(double seconds) {
    final s = seconds.round();
    if (s < 60) return '${s}s';
    if (s < 3600) return '${s ~/ 60}m ${(s % 60).toString().padLeft(2, '0')}s';
    return '${s ~/ 3600}h ${((s % 3600) ~/ 60).toString().padLeft(2, '0')}m';
  }

  /// "https://www.example.com/path" -> "example.com/path".
  static String shortUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return url;
    final host = uri.host.replaceFirst(RegExp(r'^www\.'), '');
    final path = uri.path == '/' ? '' : uri.path;
    return '$host$path';
  }

  /// Parses "92%", "92.5", "0.92" into a 0..1 fraction, or null.
  static double? rateFraction(String rate) {
    final match = RegExp(r'[\d.]+').firstMatch(rate);
    final value = match == null ? null : double.tryParse(match.group(0)!);
    if (value == null) return null;
    final fraction = value > 1 ? value / 100 : value;
    return fraction.clamp(0.0, 1.0);
  }
}
