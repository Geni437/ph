import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/event_summary.dart';

const List<String> _weekdayAbbreviations = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayFullNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// A horizontal ~14-day date strip with a dot on days that have an event —
/// a lightweight, design-system-native alternative to a full calendar-grid
/// package for something this simple.
class MiniCalendarStrip extends StatelessWidget {
  const MiniCalendarStrip({required this.events, super.key});

  final List<EventSummary> events;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(
      14,
      (i) => DateTime(today.year, today.month, today.day + i),
    );

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final day = days[index];
          final bool isToday = index == 0;
          final bool hasEvent = events.any(
            (event) => _isSameDay(event.startsAt, day),
          );
          return _DayCell(day: day, isToday: isToday, hasEvent: hasEvent);
        },
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.hasEvent,
  });

  final DateTime day;
  final bool isToday;
  final bool hasEvent;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final label = StringBuffer(_weekdayFullNames[day.weekday - 1])
      ..write(' ${day.month}/${day.day}')
      ..write(isToday ? ', today' : '')
      ..write(hasEvent ? ', has an event' : '');

    return Semantics(
      label: label.toString(),
      child: Container(
        width: 44,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isToday ? scheme.primary : scheme.surfaceContainer,
          borderRadius: AppRadii.mdRadius,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _weekdayAbbreviations[day.weekday - 1],
              style: textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${day.day}',
              style: textTheme.titleSmall?.copyWith(
                color: isToday ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: 6,
              height: 6,
              child: hasEvent
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isToday ? scheme.onPrimary : scheme.tertiary,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
