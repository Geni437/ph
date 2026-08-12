import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/event_summary.dart';
import '../providers/upcoming_events_provider.dart';
import 'dashboard_async_section.dart';
import 'mini_calendar_strip.dart';

String _formatEventDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}';
}

/// Each row is tappable, navigating to `/events/:id` using the `id`
/// `EventSummary` already has — same wiring pattern Phase 3 used for
/// `FeaturedSermonCard`.
class UpcomingEventsSection extends ConsumerWidget {
  const UpcomingEventsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(upcomingEventsProvider);
    return DashboardAsyncSection<List<EventSummary>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(upcomingEventsProvider),
      builder: (context, events) {
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Upcoming Events', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            MiniCalendarStrip(events: events),
            const SizedBox(height: AppSpacing.sm),
            if (events.isEmpty)
              Text(
                'No upcoming events yet.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              ...events.take(5).map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: PremiumCard(
                    onTap: () =>
                        context.push(AppRoutes.eventDetail(event.id)),
                    child: Row(
                      children: [
                        Column(
                          children: [
                            Text(
                              _formatEventDate(event.startsAt),
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(event.title, style: textTheme.titleSmall),
                              if (event.location != null)
                                Text(
                                  event.location!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
