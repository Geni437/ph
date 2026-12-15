/// Date wording for event screens, matching the Home service cards (24-hour
/// times, short upper-case day on badges).
library;

import '../domain/entities/church_event.dart';

const List<String> _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const List<String> _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String _two(int n) => n.toString().padLeft(2, '0');

/// "18:00"
String clock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// "January 2027" — the month headings on the Events screen.
String monthYear(DateTime t) => '${_months[t.month - 1]} ${t.year}';

/// "SAT · 18:00" — the badge on event cards.
String dayBadge(DateTime t) => '${_weekdays[t.weekday - 1].substring(0, 3).toUpperCase()} · ${clock(t)}';

/// "Saturday 19 December"
String longDay(DateTime t) => '${_weekdays[t.weekday - 1]} ${t.day} ${_months[t.month - 1]}';

/// "Saturday 19 December · 18:00 – 21:00", or across days
/// "Saturday 19 December 18:00 – Sunday 20 December 12:00".
String whenLine(ChurchEvent e) {
  final DateTime start = e.startsAt;
  final DateTime? end = e.endsAt;
  if (end == null) return '${longDay(start)} · ${clock(start)}';
  final bool sameDay = start.year == end.year && start.month == end.month && start.day == end.day;
  return sameDay
      ? '${longDay(start)} · ${clock(start)} – ${clock(end)}'
      : '${longDay(start)} ${clock(start)} – ${longDay(end)} ${clock(end)}';
}
