import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/event.dart';

const List<String> _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const List<String> _weekdayInitials = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// A month-grid calendar with event dots, per the 2026-08-17 design-token
/// handoff — replaces `EventsScreen`'s flat list-only browse with a
/// tappable month view; tapping a date filters the list below to that
/// day (composed with the existing search/category filters, not a
/// replacement for them).
class MonthCalendarGrid extends StatelessWidget {
  const MonthCalendarGrid({
    required this.visibleMonth,
    required this.events,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onPrevMonth,
    required this.onNextMonth,
    super.key,
  });

  final DateTime visibleMonth;
  final List<Event> events;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final DateTime today = DateTime.now();

    final DateTime firstOfMonth = DateTime(
      visibleMonth.year,
      visibleMonth.month,
    );
    // Sunday-first grid, matching the prototype's weekday header.
    final int leadingBlanks = firstOfMonth.weekday % 7;
    final int daysInMonth = DateTime(
      visibleMonth.year,
      visibleMonth.month + 1,
      0,
    ).day;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: onPrevMonth,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${_monthNames[visibleMonth.month - 1]} ${visibleMonth.year}',
                style: textTheme.titleSmall,
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (final label in _weekdayInitials)
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: leadingBlanks + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) return const SizedBox.shrink();
              final int day = index - leadingBlanks + 1;
              final DateTime date = DateTime(
                visibleMonth.year,
                visibleMonth.month,
                day,
              );
              final bool isToday = _isSameDay(date, today);
              final bool isSelected =
                  selectedDate != null && _isSameDay(date, selectedDate!);
              final bool hasEvent = events.any(
                (event) => _isSameDay(event.startsAt, date),
              );

              return _DayCell(
                day: day,
                isToday: isToday,
                isSelected: isSelected,
                hasEvent: hasEvent,
                onTap: () => onDateSelected(date),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.hasEvent,
    required this.onTap,
  });

  final int day;
  final bool isToday;
  final bool isSelected;
  final bool hasEvent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color? background = isSelected
        ? scheme.primary
        : (isToday ? scheme.primaryContainer : null);
    final Color foreground = isSelected
        ? scheme.onPrimary
        : (isToday ? scheme.onPrimaryContainer : scheme.onSurface);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillRadius,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$day',
                  style: textTheme.bodySmall?.copyWith(color: foreground),
                ),
                if (hasEvent)
                  Positioned(
                    bottom: 4,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? scheme.onPrimary : scheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
