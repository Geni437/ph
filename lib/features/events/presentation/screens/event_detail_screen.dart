import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/event.dart';
import '../providers/event_detail_provider.dart';
import '../utils/event_formatting.dart';
import '../widgets/rsvp_button.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEvent = ref.watch(eventDetailProvider(eventId));
    final Event? event = asyncEvent.value;

    return PremiumScaffold(
      title: event?.title ?? 'Event',
      body: asyncEvent.when(
        data: (data) => _EventDetailBody(event: data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text(
              "Couldn't load this event.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class _EventDetailBody extends StatelessWidget {
  const _EventDetailBody({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.imageUrl != null)
              Hero(
                tag: 'event-thumb-${event.id}',
                child: ClipRRect(
                  borderRadius: AppRadii.lgRadius,
                  child: CachedNetworkImage(
                    imageUrl: event.imageUrl!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const SizedBox(
                      width: double.infinity,
                      height: 180,
                    ),
                    errorWidget: (context, url, error) =>
                        const SizedBox.shrink(),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(event.title, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              text:
                  '${formatEventDate(event.startsAt)} · ${formatEventTime(event.startsAt)}'
                  '${event.endsAt != null ? ' – ${formatEventTime(event.endsAt!)}' : ''}',
            ),
            if (event.location != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _DetailRow(
                icon: Icons.location_on_outlined,
                text: event.location!,
              ),
            ],
            if (event.categoryName != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Chip(label: Text(event.categoryName!)),
            ],
            if (event.description != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(event.description!, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.xxl),
            Text('Will you be there?', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            RsvpButton(eventId: event.id),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
