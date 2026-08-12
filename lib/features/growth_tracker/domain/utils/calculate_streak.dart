/// Consecutive-day count for one habit, ending at [today] or [today]
/// minus one day. A habit not yet checked off today doesn't break the
/// streak until a full day is missed — checking in every evening, or
/// checking in tomorrow morning for "yesterday", both still count.
///
/// A standalone, pure function (not buried in the repository or a
/// provider) specifically so it's testable directly with plain date
/// sets, no Riverpod/widget scaffolding needed.
int calculateStreak(Set<DateTime> checkedDates, DateTime today) {
  final Set<DateTime> normalized = checkedDates
      .map((date) => DateTime(date.year, date.month, date.day))
      .toSet();

  DateTime cursor = DateTime(today.year, today.month, today.day);
  if (!normalized.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!normalized.contains(cursor)) return 0;
  }

  int streak = 0;
  while (normalized.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}
