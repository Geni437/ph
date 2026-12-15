import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_wall_post.dart';
import 'prayer_common.dart';

/// One request on the community wall: who asked (or "Anonymous"), the
/// request, and the "I prayed" button with how many have prayed.
class PrayerWallCard extends StatelessWidget {
  const PrayerWallCard({required this.post, required this.onPrayed, super.key});

  final PrayerWallPost post;
  final VoidCallback onPrayed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String name = post.isMine ? 'You' : (post.displayName ?? 'Anonymous');
    final bool anonymous = !post.isMine && post.displayName == null;
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: anonymous
                    ? const Icon(Icons.volunteer_activism_outlined, size: 18)
                    : Text(name.characters.first.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      prayerTimeAgo(post.createdAt),
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (post.status == PrayerStatus.answered) PrayerStatusBadge(post.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ExpandablePrayerText(post.message),
          const SizedBox(height: AppSpacing.sm),
          if (post.isMine)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                post.prayedCount == 1 ? '1 person prayed for this' : '${post.prayedCount} people prayed for this',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            )
          else
            _PrayedButton(prayed: post.iPrayed, count: post.prayedCount, onTap: onPrayed),
        ],
      ),
    );
  }
}

class _PrayedButton extends StatelessWidget {
  const _PrayedButton({required this.prayed, required this.count, required this.onTap});

  final bool prayed;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color ink = prayed ? scheme.onPrimaryContainer : scheme.primary;
    return Semantics(
      button: true,
      toggled: prayed,
      label: prayed ? 'You prayed. $count prayed' : 'I prayed. $count prayed',
      excludeSemantics: true,
      child: Material(
        color: prayed ? scheme.primaryContainer : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.pillRadius,
          side: BorderSide(color: prayed ? scheme.primaryContainer : scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(prayed ? Icons.volunteer_activism : Icons.volunteer_activism_outlined, size: 18, color: ink),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    prayed ? 'You prayed' : 'I prayed',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ink, fontWeight: FontWeight.w700),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text('$count', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ink)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
