import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../live_church/domain/entities/radio.dart';
import '../../../live_church/presentation/providers/media_server_provider.dart';
import '../providers/radio_player_controller.dart';
import '../screens/radio_screen.dart';

/// Home's Awaken Radio row: what's on, with play right there; tap for the
/// programme. Hidden when this build has no media server.
class RadioHomeRow extends ConsumerWidget {
  const RadioHomeRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final asyncNow = ref.watch(radioNowProvider);
    // Unreachable (offline, or a server without the radio) reads as off air.
    final RadioNow? now = asyncNow.hasError && !asyncNow.hasValue
        ? const RadioNow(kind: RadioOnAirKind.off, title: '', followStudio: false)
        : asyncNow.value;
    final RadioPlayerState player = ref.watch(radioPlayerControllerProvider);
    final bool canPlay =
        now != null && now.kind != RadioOnAirKind.off && now.listenUrl != null;
    final bool listening = player.active && player.playing;
    final String subtitle = now == null
        ? 'Worship and teaching, 24/7'
        : canPlay
        ? '${radioStatusLine(now)}${now.title.isEmpty ? '' : ': ${now.title}'}'
        : 'Off air right now';

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: AppRadii.cardSmRadius,
      child: InkWell(
        borderRadius: AppRadii.cardSmRadius,
        onTap: () => context.push(AppRoutes.radio),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.railOlive,
                  borderRadius: AppRadii.thumbRadius,
                ),
                child: const Icon(
                  LucideIcons.radio,
                  color: AppColors.railAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Awaken Radio', style: text.titleSmall),
                        if (now?.kind.isLive ?? false) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.onAirLight,
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Text(
                              'LIVE',
                              style: text.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: listening ? 'Pause the radio' : 'Listen to the radio',
                onPressed: !canPlay
                    ? null
                    : () => listening
                          ? unawaited(
                              ref
                                  .read(radioPlayerControllerProvider.notifier)
                                  .pause(),
                            )
                          : unawaited(
                              ref
                                  .read(radioPlayerControllerProvider.notifier)
                                  .listen(now.listenUrl!),
                            ),
                icon: Icon(
                  listening ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Above the tab bar while the radio is loaded, so listening carries on
/// anywhere in the app.
class RadioMiniBar extends ConsumerWidget {
  const RadioMiniBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RadioPlayerState player = ref.watch(radioPlayerControllerProvider);
    if (!player.active) return const SizedBox.shrink();
    final RadioNow? now = ref.watch(radioNowProvider).value;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final controller = ref.read(radioPlayerControllerProvider.notifier);
    return Material(
      color: scheme.surfaceContainerHigh,
      child: InkWell(
        onTap: () => context.push(AppRoutes.radio),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.radio, size: 20),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Awaken Radio',
                      style: text.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      now == null
                          ? ''
                          : '${radioStatusLine(now)}${now.title.isEmpty ? '' : ': ${now.title}'}',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: player.playing ? 'Pause' : 'Listen',
                onPressed: () => player.playing
                    ? unawaited(controller.pause())
                    : unawaited(controller.listen(player.url!)),
                icon: Icon(
                  player.playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Close the radio',
                onPressed: () => unawaited(controller.stop()),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
