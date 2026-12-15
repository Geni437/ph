import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/result.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/church_event.dart';
import '../event_dates.dart';
import '../providers/events_providers.dart';
import '../providers/open_link_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/events_message.dart';
import '../widgets/rsvp_bar.dart';

/// One event: cover, when and where, directions, who's coming, the story,
/// and the member's answer at the bottom.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({required this.eventId, super.key});

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  /// The answer shown straight away while it saves (and after).
  MyRsvp? _local;
  bool _saving = false;

  Future<void> _save(MyRsvp next, {required bool statusChanged}) async {
    final String? userId = ref.read(signedInUserIdProvider);
    if (userId == null) {
      unawaited(context.push(AppRoutes.login));
      return;
    }
    if (_saving) return;
    final MyRsvp? before = _local ?? ref.read(myRsvpProvider(widget.eventId)).value;
    setState(() {
      _saving = true;
      _local = next;
    });
    final result = await ref
        .read(eventsRepositoryProvider)
        .setRsvp(widget.eventId, userId, next.status, next.guestCount);
    if (!mounted) return;
    final Failure? failure = result.failureOrNull;
    setState(() {
      _saving = false;
      if (failure != null) _local = before;
    });
    if (failure != null) {
      showPremiumToast(context, failureMessage(failure));
      return;
    }
    if (statusChanged) {
      showPremiumToast(context, next.status == RsvpStatus.going ? 'See you there' : 'Thanks for letting us know');
    }
    ref
      ..invalidate(eventDetailProvider(widget.eventId))
      ..invalidate(upcomingEventsProvider)
      ..invalidate(myGoingEventsProvider);
  }

  void _choose(RsvpStatus status, MyRsvp? current) {
    if (ref.read(signedInUserIdProvider) == null) {
      unawaited(context.push(AppRoutes.login));
      return;
    }
    if (current?.status == status) return;
    unawaited(
      _save(
        MyRsvp(eventId: widget.eventId, status: status, guestCount: status == RsvpStatus.going ? current?.guestCount ?? 0 : 0),
        statusChanged: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ChurchEvent?> event = ref.watch(eventDetailProvider(widget.eventId));
    final MyRsvp? answer = _local ?? ref.watch(myRsvpProvider(widget.eventId)).value;
    final bool signedIn = ref.watch(signedInUserIdProvider) != null;
    final ChurchEvent? loaded = event.value;
    final bool ended = loaded?.hasEnded(DateTime.now()) ?? false;

    return PremiumScaffold(
      title: 'Event',
      body: Column(
        children: [
          Expanded(
            child: event.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => EventsMessage(
                text: e is Failure ? failureMessage(e) : "Couldn't load this event.",
                action: 'Try again',
                onAction: () => ref.invalidate(eventDetailProvider(widget.eventId)),
              ),
              data: (e) => e == null
                  ? const EventsMessage(text: 'This event is no longer available.')
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(eventDetailProvider(widget.eventId).future),
                      child: _Body(event: e, ended: ended),
                    ),
            ),
          ),
          if (loaded != null)
            ended
                ? const _EndedNote()
                : RsvpBar(
                    answer: answer,
                    signedIn: signedIn,
                    onChoose: (status) => _choose(status, answer),
                    onGuests: (guests) => _save(
                      MyRsvp(eventId: widget.eventId, status: RsvpStatus.going, guestCount: guests),
                      statusChanged: false,
                    ),
                  ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.event, required this.ended});

  final ChurchEvent event;
  final bool ended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Uri? directions = directionsUri(event);
    final String? place = event.place;
    final String? street = event.address?.trim();
    final String? description = event.description?.trim();

    final String goingLine = event.peopleGoing > 0
        ? '${event.peopleGoing} going'
        : ended
        ? 'No one answered'
        : 'No one yet. Be the first!';

    // Phones use the full width; wider screens keep a readable column.
    return LayoutBuilder(
      builder: (context, constraints) {
        final double side = constraints.maxWidth > 672 ? (constraints.maxWidth - 640) / 2 : AppSpacing.lg;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(side, AppSpacing.sm, side, AppSpacing.xxl),
          children: [
            ClipRRect(
              borderRadius: AppRadii.cardRadius,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    EventCover(event: event),
                    Positioned(left: AppSpacing.sm, top: AppSpacing.sm, child: EventDayBadge(startsAt: event.startsAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(event.title, style: text.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(icon: LucideIcons.calendar, title: whenLine(event)),
            if (place != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _InfoRow(
                icon: LucideIcons.mapPin,
                title: place,
                subtitle: street != null && street.isNotEmpty && street != place ? street : null,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            // Directions and who's coming, side by side.
            Row(
              children: [
                if (directions != null) ...[
                  Flexible(
                    child: _Pill(
                      icon: LucideIcons.navigation,
                      label: 'Get directions',
                      onTap: () => ref.read(openLinkProvider)(directions),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(child: _Pill(icon: LucideIcons.users, label: goingLine, tint: scheme.primary)),
              ],
            ),
            if (description != null && description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text('About', style: text.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(description, style: text.bodyLarge?.copyWith(height: 1.5)),
            ],
          ],
        );
      },
    );
  }
}

/// A small rounded label; tappable (outlined) when it has [onTap].
class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, this.onTap, this.tint});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color ink = tint ?? scheme.primary;
    final Widget body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: ink),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ink, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
    return Material(
      color: onTap == null ? scheme.primaryContainer.withValues(alpha: 0.45) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.pillRadius,
        side: onTap == null ? BorderSide.none : BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, this.subtitle, this.color});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: color ?? scheme.onSurfaceVariant),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.bodyLarge?.copyWith(color: color, fontWeight: FontWeight.w600)),
              if (subtitle != null)
                Text(subtitle!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _EndedNote extends StatelessWidget {
  const _EndedNote();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.outlineVariant))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'This event has ended.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
