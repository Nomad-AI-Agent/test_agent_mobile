DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today", "Yesterday", or "Mon, 28 Nov" for grouping runs by day.
String dayLabel(DateTime date, {DateTime? now}) {
  final today = _dateOnly(now ?? DateTime.now());
  final day = _dateOnly(date);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
  final year = day.year == today.year ? '' : ' ${day.year}';
  return '${weekdays[day.weekday - 1]}, ${day.day} ${months[day.month - 1]}$year';
}
