import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/youtube_fullscreen_orientation_mixin.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon.dart';
import '../providers/audio_player_view_model.dart';
import '../providers/sermon_detail_provider.dart';
import '../utils/sermon_formatting.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/download_button.dart';
import '../widgets/hosted_video_player.dart';

const Duration _progressSaveInterval = Duration(seconds: 15);

/// Video does not get a persistent global controller (unlike audio) — it
/// stops when the user navigates away, and this screen owns its
/// `youtube_player_iframe` controller locally, saving progress the same
/// way `AudioPlayerViewModel` does.
class SermonDetailScreen extends ConsumerStatefulWidget {
  const SermonDetailScreen({required this.sermonId, super.key});

  final String sermonId;

  @override
  ConsumerState<SermonDetailScreen> createState() => _SermonDetailScreenState();
}

class _SermonDetailScreenState extends ConsumerState<SermonDetailScreen>
    with YoutubeFullscreenOrientationMixin {
  YoutubePlayerController? _videoController;
  Timer? _progressTimer;
  String? _loadedVideoForSermonId;

  @override
  void dispose() {
    _progressTimer?.cancel();
    unawaited(_videoController?.close());
    restoreOrientation();
    super.dispose();
  }

  // Self-hosted video (hostedVideoUrl) plays through HlsVideoPlayer/Chewie,
  // which owns its own controller — there's nothing for this screen to
  // build or track playback progress on, unlike the YouTube path below.
  void _ensureVideoController(Sermon sermon) {
    if (!sermon.hasVideo || _loadedVideoForSermonId == sermon.id) return;
    _loadedVideoForSermonId = sermon.id;
    unawaited(ref.read(liveChurchRepositoryProvider).incrementViewCount(sermon.id));
    if (sermon.hasHostedVideo) return;

    _videoController = YoutubePlayerController.fromVideoId(
      videoId: sermon.videoUrl!,
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
    wireFullscreenOrientation(_videoController!);
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(
      _progressSaveInterval,
      (_) => _saveVideoProgress(sermon),
    );
  }

  Future<void> _saveVideoProgress(Sermon sermon) async {
    final controller = _videoController;
    final String? userId = _currentUserId();
    if (controller == null || userId == null) return;
    final double position = await controller.currentTime;
    final double duration = await controller.duration;
    await ref
        .read(liveChurchRepositoryProvider)
        .savePlaybackProgress(
          userId: userId,
          sermonId: sermon.id,
          positionSeconds: position.round(),
          durationSeconds: duration > 0 ? duration.round() : null,
        );
  }

  /// Best-effort, non-throwing — same reasoning as
  /// `AudioPlayerViewModel._currentUserId`.
  String? _currentUserId() {
    final status = ref.read(authStateChangesProvider).value;
    return switch (status) {
      AuthStatusAuthenticated(:final user) => user.id,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final asyncSermon = ref.watch(sermonDetailProvider(widget.sermonId));
    final Sermon? sermon = asyncSermon.value;

    return PremiumScaffold(
      title: sermon?.title ?? 'Sermon',
      actions: sermon == null
          ? null
          : [
              BookmarkButton(sermonId: sermon.id),
              DownloadButton(sermon: sermon),
            ],
      body: asyncSermon.when(
        data: (data) {
          _ensureVideoController(data);
          return _SermonDetailBody(
            sermon: data,
            videoController: _videoController,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text(
              "Couldn't load this sermon.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class _SermonDetailBody extends StatelessWidget {
  const _SermonDetailBody({
    required this.sermon,
    required this.videoController,
  });

  final Sermon sermon;
  final YoutubePlayerController? videoController;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The video player is a platform WebView under the hood —
            // Flutter's Hero flight animates a widget's bounding box by
            // scaling it, and platform views don't scale cleanly mid-
            // flight (a known source of flicker), so the Hero is only
            // used for audio sermons, which otherwise have no visual at
            // all here. Video sermons still get the page-transition
            // motion, just not the thumbnail-morph.
            if (sermon.thumbnailUrl != null && !sermon.hasVideo) ...[
              Hero(
                tag: 'sermon-thumb-${sermon.id}',
                child: ClipRRect(
                  borderRadius: AppRadii.lgRadius,
                  child: CachedNetworkImage(
                    imageUrl: sermon.thumbnailUrl!,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (sermon.hasHostedVideo)
              ClipRRect(
                borderRadius: AppRadii.lgRadius,
                child: HostedVideoPlayer(url: sermon.hostedVideoUrl!),
              )
            else if (sermon.hasYoutubeVideo && videoController != null)
              ClipRRect(
                borderRadius: AppRadii.lgRadius,
                child: YoutubePlayer(controller: videoController!),
              )
            else if (sermon.hasAudio)
              _ListenCallToAction(sermon: sermon)
            else
              // Sermons sourced straight from the ministry's Facebook page
              // (per DESIGN_SPEC.md §6) have no per-video deep link — only
              // a channel-level URL — so this links out to the videos tab
              // rather than leaving the screen with nothing to watch.
              const _WatchOnFacebookCta(),
            const SizedBox(height: AppSpacing.lg),
            Text(sermon.title, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              [
                if (sermon.speaker != null) sermon.speaker!,
                if (sermon.series != null) sermon.series!,
                formatSermonDate(sermon.publishedAt),
              ].join(' · '),
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (sermon.categoryName != null) ...[
              const SizedBox(height: AppSpacing.sm),
              // A small tonal tag, not a bordered chip that reads like a button.
              DecoratedBox(
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: AppRadii.pillRadius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  child: Text(
                    sermon.categoryName!,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                ),
              ),
            ],
            if (sermon.description != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(sermon.description!, style: textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _WatchOnFacebookCta extends StatelessWidget {
  const _WatchOnFacebookCta();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => launchUrl(
        Uri.parse('https://www.facebook.com/ProphetLincolnMinistries/videos/'),
        mode: LaunchMode.externalApplication,
      ),
      borderRadius: AppRadii.lgRadius,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadii.lgRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.thumbsUp, size: 18, color: scheme.onSurface),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Watch on Facebook',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListenCallToAction extends ConsumerWidget {
  const _ListenCallToAction({required this.sermon});

  final Sermon sermon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isPlayingThis = ref.watch(
      audioPlayerViewModelProvider.select(
        (state) => state.sermon?.id == sermon.id && state.isPlaying,
      ),
    );
    return PremiumButton(
      label: isPlayingThis ? 'Playing' : 'Listen',
      onPressed: () =>
          ref.read(audioPlayerViewModelProvider.notifier).play(sermon),
    );
  }
}
