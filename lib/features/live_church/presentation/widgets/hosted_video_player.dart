import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/hls_video_player.dart';
import '../providers/media_server_provider.dart';

/// Plays a sermon's self-hosted video, preferring the server's compressed HLS
/// version over the original upload.
class HostedVideoPlayer extends ConsumerWidget {
  const HostedVideoPlayer({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPlayback = ref.watch(hostedPlaybackProvider(url));
    return asyncPlayback.when(
      data: (playback) => playback.preparing
          ? const _Notice(
              'This video is being prepared for streaming. Check back in a few minutes.',
            )
          : HlsVideoPlayer(key: ValueKey(playback.url), streamUrl: playback.url),
      loading: () => const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(child: CircularProgressIndicator()),
      ),
      // Couldn't ask the server; the original file is the best remaining bet.
      error: (_, _) => HlsVideoPlayer(key: ValueKey(url), streamUrl: url),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
