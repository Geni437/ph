import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/community_testimony.dart';

/// A read-only public-feed card: poster name, title, description,
/// and date — no actions, mirrors `PrayerWallPostTile`'s shape minus
/// the reaction button and moderation controls (moderation lives on
/// `AdminTestimonyTile` in the review queue, not here).
class CommunityTestimonyTile extends StatelessWidget {
  const CommunityTestimonyTile({required this.testimony, super.key});

  final CommunityTestimony testimony;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(testimony.posterName, style: textTheme.titleSmall),
              ),
              Text(
                formatShortDate(testimony.createdAt),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (testimony.title?.isNotEmpty == true) ...[
            Text(testimony.title!, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(testimony.description, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
