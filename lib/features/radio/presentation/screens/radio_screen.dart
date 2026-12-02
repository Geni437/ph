import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../live_church/domain/entities/radio.dart';
import '../../../live_church/presentation/providers/media_server_provider.dart';
import '../providers/radio_player_controller.dart';

const List<String> _weekdays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

String _time(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60).format(context);

/// What the station is doing, in a member's words.
String radioStatusLine(RadioNow now) => switch (now.kind) {
  RadioOnAirKind.live => 'Live now',
  RadioOnAirKind.studio => 'Live from the service',
  RadioOnAirKind.scheduled || RadioOnAirKind.rotation => 'Now playing',
  RadioOnAirKind.off => 'Off air',
};

/// Awaken Radio: listen live, and this week's programme.
class RadioScreen extends ConsumerWidget {
  const RadioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSchedule = ref.watch(radioScheduleProvider);
    return PremiumScaffold(
      title: 'Awaken Radio',
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(radioNowProvider)
            ..invalidate(radioScheduleProvider);
          await ref
              .read(radioScheduleProvider.future)
              .catchError((_) => <RadioScheduleEntry>[]);
        },
        child: MaxWidthCenter(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxxl,
            ),
            children: [
              const _NowPlayingCard(),
              const SizedBox(height: AppSpacing.xxl),
              Semantics(
                header: true,
                child: Text(
                  'This week',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              asyncSchedule.when(
                data: (entries) => _WeekProgramme(entries: entries),
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => Text(
                  "Couldn't load the programme. Pull down to try again.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NowPlayingCard extends ConsumerWidget {
  const _NowPlayingCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final asyncNow = ref.watch(radioNowProvider);
    // Unreachable (offline, or a server without the radio) reads as off air,
    // never as an endless "Tuning in…".
    final RadioNow? now = asyncNow.hasError && !asyncNow.hasValue
        ? const RadioNow(kind: RadioOnAirKind.off, title: '', followStudio: false)
        : asyncNow.value;
    final RadioPlayerState player = ref.watch(radioPlayerControllerProvider);
    final controller = ref.read(radioPlayerControllerProvider.notifier);
    final bool live = now?.kind.isLive ?? false;
    final bool offAir =
        now != null &&
        (now.kind == RadioOnAirKind.off || now.listenUrl == null);
    final bool listening = player.active && player.playing;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.hero),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.railOlive, AppColors.railOliveDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (live) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.onAirLight,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'LIVE',
                    style: text.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                now == null ? 'Tuning in…' : radioStatusLine(now),
                style: text.labelLarge?.copyWith(
                  color: AppColors.railInkMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            offAir
                ? 'Awaken Radio is off air right now'
                : (now?.title.isNotEmpty ?? false)
                ? now!.title
                : 'Awaken Radio',
            style: text.headlineSmall?.copyWith(
              color: AppColors.railInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Worship, teaching and live services, 24 hours a day.',
            style: text.bodyMedium?.copyWith(color: AppColors.railInkMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: player.buffering && player.active
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                          color: AppColors.railAccent,
                          strokeWidth: 3,
                        ),
                      )
                    : IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.railAccent,
                          foregroundColor: AppColors.railOliveDark,
                          disabledBackgroundColor: AppColors.railInkMuted
                              .withValues(alpha: 0.3),
                        ),
                        iconSize: 32,
                        tooltip: listening ? 'Pause' : 'Listen',
                        onPressed: offAir || now == null
                            ? null
                            : () => listening
                                  ? unawaited(controller.pause())
                                  : unawaited(
                                      controller.listen(now.listenUrl!),
                                    ),
                        icon: Icon(
                          listening
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  player.problem ??
                      (listening
                          ? 'Listening live'
                          : (offAir ? 'Check back soon.' : 'Tap to listen')),
                  style: text.bodyMedium?.copyWith(
                    color: player.problem != null
                        ? AppColors.onAirDark
                        : AppColors.railInk,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The next seven days, today first; days with nothing set say so.
class _WeekProgramme extends StatelessWidget {
  const _WeekProgramme({required this.entries});

  final List<RadioScheduleEntry> entries;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          'Worship and teaching play around the clock. Programmes at set times will show here.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final List<Widget> children = [];
    for (int i = 0; i < 7; i++) {
      final DateTime day = today.add(Duration(days: i));
      final List<RadioScheduleEntry> airing =
          entries.where((e) => e.airsOn(day)).toList()
            ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
      if (airing.isEmpty) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            i == 0
                ? 'Today'
                : (i == 1 ? 'Tomorrow' : _weekdays[day.weekday % 7]),
            style: text.titleSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
      for (final RadioScheduleEntry entry in airing) {
        final Duration? length = entry.length;
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 84,
                  child: Text(
                    _time(context, entry.startMinutes),
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(entry.title, style: text.titleSmall),
                          ),
                          if (entry.isLive) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              LucideIcons.radio,
                              size: 14,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'Live',
                              style: text.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if ((entry.description ?? '').isNotEmpty ||
                          length != null)
                        Text(
                          [
                            if ((entry.description ?? '').isNotEmpty)
                              entry.description!,
                            if (length != null) '${length.inMinutes} min',
                          ].join(' · '),
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    if (children.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Text(
            'No set programmes in the next seven days. Worship and teaching play around the clock.',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
