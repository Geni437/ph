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
