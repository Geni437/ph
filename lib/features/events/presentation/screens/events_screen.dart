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
import '../widgets/month_calendar_grid.dart';

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The main events hub: search + category chips, a month calendar (per
/// the 2026-08-17 design-token handoff — tapping a date filters the list
/// below to that day, composed with the existing search/category
/// filters rather than replacing them), and the matching events list.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  late DateTime _visibleMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );
  DateTime? _selectedDate;

  Future<void> _refresh() async {
    ref
      ..invalidate(eventsProvider)
      ..invalidate(eventCategoriesProvider);
    await Future.wait<void>([
      ref.read(eventsProvider.future),
      ref.read(eventCategoriesProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  void _selectDate(DateTime date) {
    setState(() {
      // Tapping the already-selected date clears it, back to the full
      // (search/category-filtered) list.
      _selectedDate = _selectedDate != null && _isSameDay(_selectedDate!, date)
          ? null
          : date;
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncEvents = ref.watch(eventsProvider);
    final List<Event> filteredEvents = ref.watch(filteredEventsProvider);
    final DateTime? selectedDate = _selectedDate;
    final List<Event> visibleEvents = selectedDate == null
        ? filteredEvents
        : filteredEvents
              .where((event) => _isSameDay(event.startsAt, selectedDate))
              .toList();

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
      body: asyncEvents.when(
        data: (allEvents) => RefreshIndicator(
          onRefresh: _refresh,
          child: MaxWidthCenter(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: PremiumTextField(
                      label: 'Search',
                      hint: 'Search by title or location',
                      prefixIcon: Icons.search,
                      onChanged: (value) => ref
                          .read(eventsFilterProvider.notifier)
                          .setSearchQuery(value),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: EventCategoryChips(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: MonthCalendarGrid(
                      visibleMonth: _visibleMonth,
                      events: allEvents,
                      selectedDate: _selectedDate,
                      onDateSelected: _selectDate,
                      onPrevMonth: () => _shiftMonth(-1),
                      onNextMonth: () => _shiftMonth(1),
                    ),
                  ),
                  if (visibleEvents.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xxl,
                      ),
                      child: Center(
                        child: Text(
                          selectedDate == null
                              ? 'No events found.'
                              : 'No events on this day.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Column(
                        children: [
                          for (
                            int index = 0;
                            index < visibleEvents.length;
                            index++
                          )
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: StaggeredFadeSlideIn(
                                index: index,
                                child: EventCard(
                                  event: visibleEvents[index],
                                  heroTag:
                                      'event-thumb-${visibleEvents[index].id}',
                                  onTap: () => context.push(
                                    AppRoutes.eventDetail(
                                      visibleEvents[index].id,
                                    ),
                                  ),
                                ),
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EventsErrorState(
          onRetry: () => ref.invalidate(eventsProvider),
        ),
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
