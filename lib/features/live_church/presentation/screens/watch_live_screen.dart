import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/hls_video_player.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/youtube_fullscreen_orientation_mixin.dart';
import '../../../church_hub/domain/entities/live_stream_status.dart';
import '../../../church_hub/presentation/providers/live_stream_status_provider.dart';
import '../../../church_hub/presentation/widgets/live_tv_program_guide_card.dart';

/// Reads `church_hub`'s `liveStreamStatusProvider` and
/// `LiveTvProgramGuideCard` directly — a one-directional dependency, not
/// a duplicated fetch (see the Phase 3 plan for why live-stream status
/// stays owned by `church_hub`). This screen is deliberately not about
/// sermons — it's its own "TV channel" concept: a live view plus a
/// weekly program guide the admin manages independently, per client
/// feedback (see `live_tv_programs` table, distinct from
/// `service_times`).
class WatchLiveScreen extends ConsumerStatefulWidget {
  const WatchLiveScreen({super.key});

  @override
  ConsumerState<WatchLiveScreen> createState() => _WatchLiveScreenState();
}

class _WatchLiveScreenState extends ConsumerState<WatchLiveScreen>
    with YoutubeFullscreenOrientationMixin {
  YoutubePlayerController? _controller;
  String? _loadedVideoId;

  @override
  void dispose() {
    unawaited(_controller?.close());
    restoreOrientation();
    super.dispose();
  }

  void _ensureController(String videoId) {
    if (_loadedVideoId == videoId) return;
    _loadedVideoId = videoId;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
    wireFullscreenOrientation(_controller!);
  }

  @override
  Widget build(BuildContext context) {
    final asyncStatus = ref.watch(liveStreamStatusProvider);

    return PremiumScaffold(
      title: 'Live TV',
      body: asyncStatus.when(
        data: (status) => _buildBody(context, status),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text(
              "Couldn't check the live stream. Pull to refresh the dashboard and try again.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, LiveStreamStatus status) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? streamUrl = status.streamUrl;
    final String? videoId = status.youtubeVideoId;

    final Widget liveSection;
    if (!status.isLive || (streamUrl == null && videoId == null)) {
      liveSection = Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.live_tv_outlined,
                size: 48,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Not live right now', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Check back during a service — this screen updates '
                'automatically once we go live.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      final Widget player;
      if (streamUrl != null) {
        player = ClipRRect(
          borderRadius: AppRadii.lgRadius,
          child: HlsVideoPlayer(streamUrl: streamUrl),
        );
      } else {
        _ensureController(videoId!);
        player = ClipRRect(
          borderRadius: AppRadii.lgRadius,
          child: YoutubePlayer(controller: _controller!),
        );
      }
      liveSection = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          player,
          if (status.title != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(status.title!, style: textTheme.titleMedium),
          ],
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            liveSection,
            const SizedBox(height: AppSpacing.xxl),
            const LiveTvProgramGuideCard(),
          ],
        ),
      ),
    );
  }
}
