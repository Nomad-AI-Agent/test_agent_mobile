import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today", "Yesterday", or "Mon, 28 Nov" for grouping runs by day,
/// in the app's current language.
String dayLabel(BuildContext context, DateTime date, {DateTime? now}) {
  final today = _dateOnly(now ?? DateTime.now());
  final day = _dateOnly(date);
  final diff = today.difference(day).inDays;
  if (diff == 0) return context.tr(LocaleKeys.history_day_today);
  if (diff == 1) return context.tr(LocaleKeys.history_day_yesterday);
  final pattern = day.year == today.year ? 'EEE, d MMM' : 'EEE, d MMM y';
  return DateFormat(pattern, context.locale.toString()).format(day);
}
