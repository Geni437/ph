import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../live_church/presentation/utils/sermon_formatting.dart';
import '../../domain/entities/featured_sermon.dart';
import '../providers/featured_sermon_provider.dart';
import 'dashboard_async_section.dart';

/// A hero card — full-width image, a centered play affordance, and a
/// "Featured Sermon" tag — per the 2026-08-17 design-token handoff.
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
          padding: EdgeInsets.zero,
          onTap: () => context.push(AppRoutes.sermonDetail(sermon.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: sermon.thumbnailUrl != null
                          ? CachedNetworkImage(
                              imageUrl: sermon.thumbnailUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  Container(color: scheme.surfaceContainerHighest),
                              errorWidget: (context, url, error) =>
                                  Container(color: scheme.surfaceContainerHighest),
                            )
                          : Container(color: scheme.surfaceContainerHighest),
                    ),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.surface.withValues(alpha: 0.55),
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 28,
                        color: scheme.onSurface,
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.md,
                      left: AppSpacing.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: AppRadii.pillRadius,
                        ),
                        child: Text(
                          'FEATURED SERMON',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      sermon.title,
                      style: textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      [
                        if (sermon.speaker != null) sermon.speaker!,
                        formatSermonDate(sermon.publishedAt),
                      ].join(' · '),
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
