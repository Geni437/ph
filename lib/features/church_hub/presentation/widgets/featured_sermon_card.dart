import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/featured_sermon.dart';
import '../providers/featured_sermon_provider.dart';
import 'dashboard_async_section.dart';

/// Tappable, navigating to `/sermons/:id` using the `id` it already has —
/// `live_church`'s `sermonDetailProvider` fetches the same `sermons` row.
class FeaturedSermonCard extends ConsumerWidget {
  const FeaturedSermonCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(featuredSermonProvider);
    return DashboardAsyncSection<FeaturedSermon?>(
      value: asyncValue,
      onRetry: () => ref.invalidate(featuredSermonProvider),
      builder: (context, sermon) {
        if (sermon == null) return const SizedBox.shrink();
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return PremiumCard(
          onTap: () => context.push(AppRoutes.sermonDetail(sermon.id)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sermon.thumbnailUrl != null)
                ClipRRect(
                  borderRadius: AppRadii.mdRadius,
                  child: Image.network(
                    sermon.thumbnailUrl!,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(width: 64, height: 64),
                  ),
                ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Featured Sermon',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(sermon.title, style: textTheme.titleSmall),
                    if (sermon.speaker != null)
                      Text(
                        sermon.speaker!,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
