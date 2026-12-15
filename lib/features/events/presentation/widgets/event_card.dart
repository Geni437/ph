import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/brand_art.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/church_event.dart';
import '../event_dates.dart';

/// An event's cover picture, or the church's community art when it has none
/// (or the picture can't load).
class EventCover extends StatelessWidget {
  const EventCover({required this.event, super.key});

  final ChurchEvent event;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Image.asset(
      CardBackground.community.asset,
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
    );
    final String? url = event.imageUrl?.trim();
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHigh),
    );
  }
}

/// The day-and-time badge on covers, like the Home service cards.
class EventDayBadge extends StatelessWidget {
  const EventDayBadge({required this.startsAt, super.key});

  final DateTime startsAt;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: AppRadii.pillRadius),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: 4),
      child: Text(
        dayBadge(startsAt),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}

/// One event in the Events list: cover with the day badge, then the title,
/// time and place.
class EventCard extends StatelessWidget {
  const EventCard({required this.event, required this.onTap, super.key});

  final ChurchEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? place = event.place;
    final String time = event.endsAt == null
        ? '${longDay(event.startsAt)} · ${clock(event.startsAt)}'
        : '${longDay(event.startsAt)} · ${clock(event.startsAt)} – ${clock(event.endsAt!)}';
    return Semantics(
      button: true,
      label: '${event.title}, $time${place == null ? '' : ', $place'}',
      excludeSemantics: true,
      child: PremiumCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpacing.xs),
                  _Line(icon: LucideIcons.clock, text: time, color: scheme.onSurfaceVariant),
                  if (place != null) ...[
                    const SizedBox(height: 2),
                    _Line(icon: LucideIcons.mapPin, text: place, color: scheme.onSurfaceVariant),
                  ],
                  if (event.peopleGoing > 0) ...[
                    const SizedBox(height: 2),
                    _Line(icon: LucideIcons.users, text: '${event.peopleGoing} going', color: scheme.primary),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: AppSpacing.xs + 2),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
