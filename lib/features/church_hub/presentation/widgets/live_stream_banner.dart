import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/live_stream_status.dart';
import '../providers/live_stream_status_provider.dart';
import 'dashboard_async_section.dart';

/// Renders nothing when not live, so it never occupies dashboard space
/// with an inert banner. Tappable when live, navigating to `/live`.
class LiveStreamBanner extends ConsumerWidget {
  const LiveStreamBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(liveStreamStatusProvider);
    return DashboardAsyncSection<LiveStreamStatus>(
      value: asyncValue,
      onRetry: () => ref.invalidate(liveStreamStatusProvider),
      loadingHeight: 0,
      builder: (context, status) {
        if (!status.isLive) return const SizedBox.shrink();
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;

        return PremiumCard(
          variant: PremiumCardVariant.gradient,
          onTap: () => context.push(AppRoutes.live),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: scheme.error,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LIVE NOW',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (status.title != null)
                      Text(
                        status.title!,
                        style: textTheme.titleSmall?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                  ],
                ),
              ),
              if (status.thumbnailUrl != null)
                ClipRRect(
                  borderRadius: AppRadii.smRadius,
                  child: CachedNetworkImage(
                    imageUrl: status.thumbnailUrl!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const SizedBox(width: 40, height: 40),
                    errorWidget: (context, url, error) =>
                        const SizedBox(width: 40, height: 40),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
