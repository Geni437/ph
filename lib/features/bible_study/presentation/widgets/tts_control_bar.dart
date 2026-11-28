import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../providers/tts_narration_controller.dart';
import '../providers/tts_narration_state.dart';

const List<double> _rateSteps = [0.75, 1, 1.25, 1.5];

/// In-screen play/pause/speed controls for narrating [segments] aloud —
/// separate from the sermon `MiniAudioPlayerBar`, since this stops when
/// the screen is left rather than persisting app-wide.
class TtsControlBar extends ConsumerWidget {
  const TtsControlBar({required this.segments, super.key});

  final List<String> segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TtsNarrationState state = ref.watch(ttsNarrationControllerProvider);
    final notifier = ref.read(ttsNarrationControllerProvider.notifier);
    final bool isSpeaking = state.status == TtsPlaybackStatus.speaking;
    final bool isPaused = state.status == TtsPlaybackStatus.paused;
    final bool isActive = isSpeaking || isPaused;

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: AppRadii.lgRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: isSpeaking ? 'Pause narration' : 'Listen',
              icon: Icon(isSpeaking ? Icons.pause_circle : Icons.play_circle),
              iconSize: 32,
              onPressed: () {
                if (isSpeaking) {
                  unawaited(notifier.pause());
                } else if (isPaused) {
                  notifier.resume();
                } else {
                  notifier.start(segments);
                }
              },
            ),
            if (isActive) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${state.currentSegmentIndex + 1} / ${state.segments.length}',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const Spacer(),
            TextButton(
              onPressed: () =>
                  unawaited(notifier.setRate(_nextRate(state.rate))),
              child: Text('${state.rate}x'),
            ),
            if (isActive)
              IconButton(
                tooltip: 'Stop',
                icon: const Icon(Icons.stop_circle_outlined),
                onPressed: notifier.stop,
              ),
          ],
        ),
      ),
    );
  }

  double _nextRate(double current) {
    final int index = _rateSteps.indexOf(current);
    return _rateSteps[(index + 1) % _rateSteps.length];
  }
}
