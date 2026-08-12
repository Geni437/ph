import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../providers/audio_player_view_model.dart';

/// Persistent app-shell mini-player, composed in `app.dart` alongside
/// `ConnectivityBanner` — survives navigation since `AudioPlayerViewModel`
/// is `keepAlive`. Renders nothing while no sermon is loaded.
class MiniAudioPlayerBar extends ConsumerWidget {
  const MiniAudioPlayerBar({this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioPlayerViewModelProvider);
    final sermon = state.sermon;
    if (sermon == null) return const SizedBox.shrink();

    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Duration? duration = state.duration;
    final double fraction = (duration != null && duration.inSeconds > 0)
        ? (state.position.inMilliseconds / duration.inMilliseconds).clamp(
            0.0,
            1.0,
          )
        : 0.0;

    return SafeArea(
      top: false,
      child: Material(
        color: scheme.surfaceContainerHigh,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: fraction,
                minHeight: 2,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            sermon.title,
                            style: textTheme.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (sermon.speaker != null)
                            Text(
                              sermon.speaker!,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          if (state.errorMessage != null)
                            Text(
                              state.errorMessage!,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.error,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: state.isPlaying ? 'Pause' : 'Play',
                      icon: state.isBuffering
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              state.isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                              size: 32,
                              color: scheme.primary,
                            ),
                      onPressed: state.isBuffering
                          ? null
                          : () => ref
                                .read(audioPlayerViewModelProvider.notifier)
                                .togglePlayPause(),
                    ),
                    IconButton(
                      tooltip: 'Stop',
                      icon: const Icon(Icons.close),
                      onPressed: () => ref
                          .read(audioPlayerViewModelProvider.notifier)
                          .stop(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
