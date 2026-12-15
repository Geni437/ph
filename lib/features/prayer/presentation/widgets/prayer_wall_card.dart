import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_wall_post.dart';
import 'prayer_common.dart';

/// One request on the community wall, kept compact so several fit on a
/// phone screen: who asked (or "Anonymous") and when, the "I prayed"
/// button beside them, then the request (four lines, "Read more").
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
    final bool answered = post.status == PrayerStatus.answered;
    final TextStyle? muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return PremiumCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: anonymous
                    ? const Icon(Icons.volunteer_activism_outlined, size: 14)
                    : Text(
                        name.characters.first.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            prayerTimeAgo(post.createdAt),
                            style: muted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (answered) ...[
                          Text(' · ', style: muted),
                          Icon(Icons.check_circle, size: 12, color: scheme.primary),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              'Answered',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (post.isMine)
                Text(post.prayedCount == 1 ? '1 prayed' : '${post.prayedCount} prayed', style: muted)
              else
                _PrayedButton(prayed: post.iPrayed, count: post.prayedCount, onTap: onPrayed),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ExpandablePrayerText(post.message, maxLines: 4, fontSize: 16),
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
    final TextStyle? label = Theme.of(context).textTheme.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w700);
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
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(prayed ? Icons.volunteer_activism : Icons.volunteer_activism_outlined, size: 16, color: ink),
                  const SizedBox(width: 6),
                  Text(prayed ? 'You prayed' : 'I prayed', style: label),
                  if (count > 0) ...[
                    const SizedBox(width: 6),
                    Text('$count', style: label?.copyWith(fontWeight: FontWeight.w500)),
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
