/// Hand-rolled, same convention as `live_church`'s `formatSermonDate` and
/// `events`' `formatEventDate` — this codebase doesn't depend on `intl`
/// for date formatting. Promoted here rather than duplicated a third
/// time now that `prayer_requests` needs the same "Mon Day, Year" shape.
String formatShortDate(DateTime date) {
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

/// Chat-style timestamp — a bare time for something from today (matching
/// WhatsApp/Messenger's convention of not repeating today's date next to
/// every message), [formatShortDate] otherwise.
String formatChatTimestamp(DateTime date) {
  final DateTime now = DateTime.now();
  final bool isToday =
      date.year == now.year && date.month == now.month && date.day == now.day;
  if (!isToday) return formatShortDate(date);

  final int hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$minute $period';
}
