import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/event_summary.dart';
import '../providers/upcoming_events_provider.dart';
import 'dashboard_async_section.dart';

const List<String> _monthAbbreviations = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Home's "Upcoming" section, per the 2026-08-17 design-token handoff —
/// a single day/month-badge card for the very next event, rather than
/// `UpcomingEventsSection`'s fuller mini-calendar + 5-event list (kept
/// further down the dashboard for members who want more than a glance).
class NextEventCard extends ConsumerWidget {
  const NextEventCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(upcomingEventsProvider);
    return DashboardAsyncSection<List<EventSummary>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(upcomingEventsProvider),
      builder: (context, events) {
        if (events.isEmpty) return const SizedBox.shrink();
        final EventSummary event = events.first;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return PremiumCard(
          onTap: () => context.push(AppRoutes.eventDetail(event.id)),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: AppRadii.smRadius,
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${event.startsAt.day}',
                      style: textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        height: 1,
                      ),
                    ),
                    Text(
                      _monthAbbreviations[event.startsAt.month - 1],
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event.title,
                      style: textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (event.location != null)
                      Text(
                        event.location!,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        );
      },
    );
  }
}
