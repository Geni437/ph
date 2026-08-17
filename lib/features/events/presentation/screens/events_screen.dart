import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../../core/widgets/staggered_fade_slide_in.dart';
import '../../domain/entities/event.dart';
import '../providers/event_categories_provider.dart';
import '../providers/events_filter_provider.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/event_category_chips.dart';

/// The main events hub: search + category chips + the upcoming events
/// list. Mirrors `live_church`'s `SermonsScreen` shape, minus the
/// audio-specific tabs/frequency toggle it doesn't need.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(eventsProvider)
      ..invalidate(eventCategoriesProvider);
    await Future.wait<void>([
      ref.read(eventsProvider.future),
      ref.read(eventCategoriesProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEvents = ref.watch(eventsProvider);
    final List<Event> filteredEvents = ref.watch(filteredEventsProvider);

    return PremiumScaffold(
      title: 'Events',
      large: true,
      actions: [
        IconButton(
          tooltip: 'My Events',
          icon: const Icon(Icons.event_available_outlined),
          onPressed: () => context.push(AppRoutes.myEvents),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: PremiumTextField(
              label: 'Search',
              hint: 'Search by title or location',
              prefixIcon: Icons.search,
              onChanged: (value) =>
                  ref.read(eventsFilterProvider.notifier).setSearchQuery(value),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: EventCategoryChips(),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncEvents.when(
              data: (_) => RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: MaxWidthCenter(
                  child: filteredEvents.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.xxl,
                              ),
                              child: Center(child: Text('No events found.')),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: filteredEvents.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final Event event = filteredEvents[index];
                            return StaggeredFadeSlideIn(
                              index: index,
                              child: EventCard(
                                event: event,
                                heroTag: 'event-thumb-${event.id}',
                                onTap: () => context.push(
                                  AppRoutes.eventDetail(event.id),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _EventsErrorState(
                onRetry: () => ref.invalidate(eventsProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventsErrorState extends StatelessWidget {
  const _EventsErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: scheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              "Couldn't load events.",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
