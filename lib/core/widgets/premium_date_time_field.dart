import 'package:flutter/material.dart';

import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _formatDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

String _formatTime(TimeOfDay time) {
  final int hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final String minute = time.minute.toString().padLeft(2, '0');
  final String period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour12:$minute $period';
}

/// A labeled row that opens [showDatePicker] (and, if [includeTime] is
/// true, [showTimePicker] immediately after) and reports the combined
/// result via [onChanged] — used by every admin form with a date/time
/// (Events' start/end, Announcements' expiry, Notifications' schedule,
/// Prayer Focus' week start).
class PremiumDateTimeField extends StatelessWidget {
  const PremiumDateTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.includeTime = true,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool includeTime;
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: firstDate ?? DateTime(now.year - 5),
      lastDate: lastDate ?? DateTime(now.year + 5),
    );
    if (pickedDate == null || !context.mounted) return;

    if (!includeTime) {
      onChanged(DateTime(pickedDate.year, pickedDate.month, pickedDate.day));
      return;
    }

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: value == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(value!),
    );
    if (pickedTime == null || !context.mounted) return;

    onChanged(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final DateTime? current = value;
    final String display = current == null
        ? 'Select a date${includeTime ? ' & time' : ''}'
        : includeTime
            ? '${_formatDate(current)} · ${_formatTime(TimeOfDay.fromDateTime(current))}'
            : _formatDate(current);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          borderRadius: AppRadii.mdRadius,
          onTap: () => _pick(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: AppRadii.mdRadius,
              border: Border.all(color: scheme.outline),
            ),
            child: Row(
              children: [
                Icon(
                  includeTime ? Icons.event_outlined : Icons.calendar_today_outlined,
                  color: scheme.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    display,
                    style: textTheme.bodyLarge?.copyWith(
                      color: current == null ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
