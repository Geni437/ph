import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../domain/entities/church_event.dart';
import '../event_dates.dart';
import '../providers/events_providers.dart';
import '../widgets/event_card.dart';
import '../widgets/events_message.dart';

/// Upcoming published events grouped by month — or, with [onlyMine], the
/// ones the member said they're going to (Profile → My events).
class EventsScreen extends ConsumerWidget {
  const EventsScreen({this.onlyMine = false, super.key});

  final bool onlyMine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ChurchEvent>> events =
        ref.watch(onlyMine ? myGoingEventsProvider : upcomingEventsProvider);
    final bool signedIn = ref.watch(signedInUserIdProvider) != null;
    Future<void> refresh() =>
        onlyMine ? ref.refresh(myGoingEventsProvider.future) : ref.refresh(upcomingEventsProvider.future);

    return PremiumScaffold(
      title: onlyMine ? 'My events' : 'Events',
      body: RefreshIndicator(
        onRefresh: refresh,
        child: onlyMine && !signedIn
            ? EventsMessage(
                text: 'Sign in to see the events you said you are going to.',
                action: 'Sign in',
                onAction: () => context.push(AppRoutes.login),
              )
            : events.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => EventsMessage(
                  text: e is Failure ? failureMessage(e) : "Couldn't load events.",
                  action: 'Try again',
                  onAction: () => ref.invalidate(onlyMine ? myGoingEventsProvider : upcomingEventsProvider),
                ),
                data: (list) => list.isEmpty
                    ? onlyMine
                          ? EventsMessage(
                              text: "You haven't said you're going to anything yet.",
                              action: 'See all events',
                              onAction: () => context.pushReplacement(AppRoutes.events),
                            )
                          : const EventsMessage(text: 'No events are planned right now. Check back soon.')
                    : _MonthList(events: list),
              ),
      ),
    );
  }
}

class _MonthList extends StatelessWidget {
  const _MonthList({required this.events});

  final List<ChurchEvent> events;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];
    String? month;
    for (final ChurchEvent e in events) {
      final String heading = monthYear(e.startsAt);
      if (heading != month) {
        month = heading;
        children.add(
          Padding(
            padding: EdgeInsets.only(top: children.isEmpty ? 0 : AppSpacing.xl, bottom: AppSpacing.md),
            child: Semantics(
              header: true,
              child: Text(heading, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
            ),
          ),
        );
      } else {
        children.add(const SizedBox(height: AppSpacing.md));
      }
      children.add(EventCard(event: e, onTap: () => context.push(AppRoutes.eventDetail(e.id))));
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
      children: children,
    );
  }
}
