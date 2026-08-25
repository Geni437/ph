import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/live_tv_program.dart';
import '../providers/live_tv_programs_provider.dart';
import 'dashboard_async_section.dart';

const List<String> _dayNames = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

String _formatTime(String rawTime) {
  final parts = rawTime.split(':');
  final hour24 = int.parse(parts[0]);
  final minute = parts[1];
  final period = hour24 < 12 ? 'AM' : 'PM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:$minute $period';
}

/// Live TV's weekly program guide — grouped by day, with a "LIVE" badge
/// on slots the admin flagged as a live broadcast rather than scheduled
/// content. Replaces `ServiceTimesCard` in this specific screen (that
/// widget/table is untouched, still used elsewhere).
class LiveTvProgramGuideCard extends ConsumerWidget {
  const LiveTvProgramGuideCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(liveTvProgramsProvider);
    return DashboardAsyncSection<List<LiveTvProgram>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(liveTvProgramsProvider),
      builder: (context, programs) {
        if (programs.isEmpty) return const SizedBox.shrink();
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        // Already ordered by (day_of_week, start_time) from the query —
        // group sequentially rather than re-sorting.
        final Map<int, List<LiveTvProgram>> byDay = {};
        for (final program in programs) {
          byDay.putIfAbsent(program.dayOfWeek, () => []).add(program);
        }

        return PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('This Week’s Program', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              for (final entry in byDay.entries) ...[
                Text(
                  _dayNames[entry.key],
                  style: textTheme.labelMedium?.copyWith(color: scheme.primary),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final program in entry.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(program.title, style: textTheme.bodyMedium),
                                  ),
                                  if (program.isLive) ...[
                                    const SizedBox(width: AppSpacing.xs),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.error,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'LIVE',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: scheme.onError,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (program.description != null)
                                Text(
                                  program.description!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          program.endTime == null
                              ? _formatTime(program.startTime)
                              : '${_formatTime(program.startTime)} – '
                                    '${_formatTime(program.endTime!)}',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
