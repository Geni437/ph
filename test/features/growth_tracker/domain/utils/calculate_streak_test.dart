import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/growth_tracker/domain/utils/calculate_streak.dart';

void main() {
  final DateTime today = DateTime(2026, 8, 11);

  test('an empty set is a streak of 0', () {
    expect(calculateStreak({}, today), 0);
  });

  test('checked only today is a streak of 1', () {
    expect(calculateStreak({today}, today), 1);
  });

  test('checked today and yesterday continues the streak to 2', () {
    final yesterday = today.subtract(const Duration(days: 1));
    expect(calculateStreak({today, yesterday}, today), 2);
  });

  test(
    'not checked today but checked yesterday still counts (grace period)',
    () {
      final yesterday = today.subtract(const Duration(days: 1));
      final dayBefore = today.subtract(const Duration(days: 2));
      expect(calculateStreak({yesterday, dayBefore}, today), 2);
    },
  );

  test('a gap breaks the streak', () {
    final threeDaysAgo = today.subtract(const Duration(days: 3));
    expect(calculateStreak({today, threeDaysAgo}, today), 1);
  });

  test('neither today nor yesterday checked is a streak of 0', () {
    final threeDaysAgo = today.subtract(const Duration(days: 3));
    expect(calculateStreak({threeDaysAgo}, today), 0);
  });

  test('time-of-day components are ignored when comparing dates', () {
    final todayWithTime = DateTime(2026, 8, 11, 23, 59);
    expect(calculateStreak({todayWithTime}, today), 1);
  });
}
