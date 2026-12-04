import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';

/// Small display helpers for run data.
class RunFormatters {
  RunFormatters._();

  /// "just now", "5m ago", "3h ago", "2d ago", or "12 Nov" (in the app's
  /// current language).
  static String timeAgo(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return LocaleKeys.shared_time_justNow.tr();
    if (diff.inMinutes < 60) {
      return LocaleKeys.shared_time_minutesAgo.plural(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return LocaleKeys.shared_time_hoursAgo.plural(diff.inHours);
    }
    if (diff.inDays < 7) {
      return LocaleKeys.shared_time_daysAgo.plural(diff.inDays);
    }
    return LocaleKeys.shared_time_dayMonth.tr(
      namedArgs: {'day': '${time.day}', 'month': _months[time.month - 1].tr()},
    );
  }

  static const _months = [
    LocaleKeys.shared_months_jan,
    LocaleKeys.shared_months_feb,
    LocaleKeys.shared_months_mar,
    LocaleKeys.shared_months_apr,
    LocaleKeys.shared_months_may,
    LocaleKeys.shared_months_jun,
    LocaleKeys.shared_months_jul,
    LocaleKeys.shared_months_aug,
    LocaleKeys.shared_months_sep,
    LocaleKeys.shared_months_oct,
    LocaleKeys.shared_months_nov,
    LocaleKeys.shared_months_dec,
  ];

  /// "42s", "1m 12s", "1h 03m" (in the app's current language).
  static String duration(double seconds) {
    final s = seconds.round();
    if (s < 60) {
      return LocaleKeys.shared_duration_seconds.tr(namedArgs: {'s': '$s'});
    }
    if (s < 3600) {
      return LocaleKeys.shared_duration_minutesSeconds.tr(
        namedArgs: {
          'm': '${s ~/ 60}',
          's': (s % 60).toString().padLeft(2, '0'),
        },
      );
    }
    return LocaleKeys.shared_duration_hoursMinutes.tr(
      namedArgs: {
        'h': '${s ~/ 3600}',
        'm': ((s % 3600) ~/ 60).toString().padLeft(2, '0'),
      },
    );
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
