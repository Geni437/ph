/// Hand-rolled, same convention as `church_hub`'s `_formatEventDate` —
/// this codebase doesn't depend on `intl` for date formatting.
String formatSermonDate(DateTime date) {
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

/// `mm:ss`, or `h:mm:ss` once an hour is reached — used by both the
/// sermon card's duration label and the audio player's scrubber.
String formatClockDuration(Duration duration) {
  final int hours = duration.inHours;
  final int minutes = duration.inMinutes.remainder(60);
  final String seconds = duration.inSeconds.remainder(60).toString().padLeft(
    2,
    '0',
  );
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }
  return '$minutes:$seconds';
}
