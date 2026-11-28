import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/overline_text.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../domain/entities/live_tv_segment.dart';
import '../providers/live_tv_segments_provider.dart';
import 'dashboard_async_section.dart';

/// Always occupies dashboard space, live or not — a hero card, service
/// title/meta, and a CTA, per design-handoff/DESIGN_SPEC.md §5.1. Shows a
/// "nothing live right now" placeholder instead of disappearing when there
/// is no live segment, so Home always has a Live Service section to show.
///
/// Reads [liveTvSegmentsProvider] (live segment first, if any) rather than
/// the old singleton `live_stream_status` row — see `LiveTvSegment`'s doc
/// comment for why that was replaced.
class LiveStreamBanner extends ConsumerWidget {
  const LiveStreamBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(liveTvSegmentsProvider);
    return DashboardAsyncSection<List<LiveTvSegment>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(liveTvSegmentsProvider),
      loadingHeight: 0,
      builder: (context, segments) {
        final LiveTvSegment? live = segments.where((s) => s.isLive).firstOrNull;
        final bool isLive = live != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroCard(
              logoAsset: 'assets/branding/awaken_logo_icon.png',
              isLive: isLive,
              onTapPlay: () => context.push(AppRoutes.live),
            ),
            const SizedBox(height: AppSpacing.md),
            const OverlineText('Live service'),
            const SizedBox(height: 2),
            Text(
              isLive
                  ? (live.title ?? 'Sunday Service')
                  : 'No service streaming right now',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumButton(
              label: isLive ? 'Join the live service' : 'View service times',
              onPressed: () => context.push(AppRoutes.live),
            ),
          ],
        );
      },
    );
  }
}
