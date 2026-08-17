import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/event.dart';
import '../utils/event_formatting.dart';

/// The base event-list tile — reused by `EventsScreen`'s browse list and
/// `MyEventsScreen`'s "going" list.
class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.onTap,
    this.heroTag,
    super.key,
  });

  final Event event;
  final VoidCallback onTap;

  /// When set, wraps the thumbnail in a [Hero] so it flies into a
  /// matching tag on the pushed detail screen. Left unset on lists
  /// where the same event could appear twice on screen at once, which
  /// would otherwise collide.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget thumbnail = ClipRRect(
      borderRadius: AppRadii.mdRadius,
      child: event.imageUrl != null
          ? CachedNetworkImage(
              imageUrl: event.imageUrl!,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  _EventThumbnailPlaceholder(scheme: scheme),
              errorWidget: (context, url, error) =>
                  _EventThumbnailPlaceholder(scheme: scheme),
            )
          : _EventThumbnailPlaceholder(scheme: scheme),
    );

    return PremiumCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heroTag == null)
            thumbnail
          else
            Hero(tag: heroTag!, child: thumbnail),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.title,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${formatEventDate(event.startsAt)} · ${formatEventTime(event.startsAt)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (event.location != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    event.location!,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (event.categoryName != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    event.categoryName!,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventThumbnailPlaceholder extends StatelessWidget {
  const _EventThumbnailPlaceholder({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.calendar_month_outlined,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
