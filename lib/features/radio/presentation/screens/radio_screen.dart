import 'dart:async';
import 'dart:math' as math;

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

/// Awaken Radio, laid out like a podcast player: the station's cover, what's
/// on with a progress line, one big play button, and the week's programme as
/// an episode list.
class RadioScreen extends ConsumerWidget {
  const RadioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSchedule = ref.watch(radioScheduleProvider);
    final asyncNow = ref.watch(radioNowProvider);
    // Unreachable (offline, or a server without the radio) reads as off air,
    // never as an endless "Tuning in…".
    final RadioNow? now = asyncNow.hasError && !asyncNow.hasValue
        ? const RadioNow(
            kind: RadioOnAirKind.off,
            title: '',
            followStudio: false,
          )
        : asyncNow.value;
    final List<RadioScheduleEntry> entries = asyncSchedule.value ?? const [];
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
              _Player(now: now, entries: entries),
              const SizedBox(height: AppSpacing.xxl),
              Semantics(
                header: true,
                child: Text(
                  'Programme',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              asyncSchedule.when(
                data: (entries) =>
                    _Episodes(entries: entries, onNowId: now?.scheduleId),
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

class _Player extends ConsumerStatefulWidget {
  const _Player({required this.now, required this.entries});

  final RadioNow? now;
  final List<RadioScheduleEntry> entries;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Keeps the progress line and "started … ago" moving.
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final RadioNow? now = widget.now;
    final RadioPlayerState player = ref.watch(radioPlayerControllerProvider);
    final controller = ref.read(radioPlayerControllerProvider.notifier);
    final bool live = now?.kind.isLive ?? false;
    final bool offAir =
        now != null &&
        (now.kind == RadioOnAirKind.off || now.listenUrl == null);
    final bool listening = player.active && player.playing;
    final bool buffering = player.buffering && player.active;

    // A programme with a known length gets a real progress line.
    final RadioScheduleEntry? airing = now?.scheduleId == null
        ? null
        : widget.entries.where((e) => e.id == now!.scheduleId).firstOrNull;
    final Duration? length = airing?.length;
    final DateTime? startedAt = now?.startedAt;
    final Duration elapsed = startedAt == null
        ? Duration.zero
        : DateTime.now().difference(startedAt);
    final double? progress = length == null || length.inSeconds == 0
        ? null
        : (elapsed.inSeconds / length.inSeconds).clamp(0.0, 1.0);

    final String title = offAir
        ? 'Off air right now'
        : (now?.title.isNotEmpty ?? false)
        ? now!.title
        : 'Awaken Radio';

    return Column(
      children: [
        _Cover(animate: listening && !buffering, live: live),
        const SizedBox(height: AppSpacing.xl),
        _StatusChip(now: now),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          offAir
              ? 'Worship, teaching and live services. Check back soon.'
              : (now?.nextTitle?.isNotEmpty ?? false)
              ? 'Up next: ${now!.nextTitle}'
              : 'Worship, teaching and live services, 24 hours a day.',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        _ProgressLine(
          progress: progress,
          live: !offAir && progress == null,
          left: startedAt == null || offAir ? '' : _ago(elapsed),
          right: length == null
              ? (offAir ? '' : 'LIVE')
              : _left(length - elapsed),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: 76,
          height: 76,
          child: buffering
              ? Padding(
                  padding: const EdgeInsets.all(18),
                  child: CircularProgressIndicator(
                    color: scheme.primary,
                    strokeWidth: 3,
                  ),
                )
              : IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.railOlive,
                    foregroundColor: AppColors.railAccent,
                    disabledBackgroundColor: scheme.surfaceContainerHigh,
                  ),
                  iconSize: 40,
                  tooltip: listening ? 'Pause' : 'Listen',
                  onPressed: offAir || now == null
                      ? null
                      : () => listening
                            ? unawaited(controller.pause())
                            : unawaited(controller.listen(now.listenUrl!)),
                  icon: Icon(
                    listening ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: offAir || now == null
                        ? scheme.onSurfaceVariant
                        : AppColors.railAccent,
                  ),
                ),
        ),
        if (player.problem != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            player.problem!,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
      ],
    );
  }

  static String _ago(Duration d) {
    if (d.inMinutes < 1) return 'Just started';
    if (d.inHours < 1) return 'Started ${d.inMinutes} min ago';
    return 'Started ${d.inHours} h ${d.inMinutes % 60} min ago';
  }

  static String _left(Duration d) {
    if (d.isNegative || d.inMinutes < 1) return 'Ending';
    if (d.inHours < 1) return '${d.inMinutes} min left';
    return '${d.inHours} h ${d.inMinutes % 60} min left';
  }
}

/// The station's cover art: the olive brand square with sound bars that move
/// while listening (still when reduced motion is on).
class _Cover extends StatefulWidget {
  const _Cover({required this.animate, required this.live});

  final bool animate;
  final bool live;

  @override
  State<_Cover> createState() => _CoverState();
}

class _CoverState extends State<_Cover> with SingleTickerProviderStateMixin {
  late final AnimationController _bars = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Cover oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool still = MediaQuery.of(context).disableAnimations;
    if (widget.animate && !still) {
      if (!_bars.isAnimating) unawaited(_bars.repeat());
    } else {
      _bars.stop();
    }
  }

  @override
  void dispose() {
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double side = constraints.maxWidth.clamp(0, 320).toDouble();
        return Center(
          child: Container(
            width: side,
            height: side,
            padding: EdgeInsets.all(side * 0.08),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.hero),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3A4A17), AppColors.railOliveDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.railOliveDark.withValues(alpha: 0.25),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      LucideIcons.radio,
                      color: AppColors.railAccent,
                      size: 22,
                    ),
                    const Spacer(),
                    if (widget.live)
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
                          'ON AIR',
                          style: text.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  height: side * 0.26,
                  child: AnimatedBuilder(
                    animation: _bars,
                    builder: (context, _) => Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < 14; i++) ...[
                          if (i > 0) SizedBox(width: side * 0.012),
                          Expanded(
                            child: FractionallySizedBox(
                              heightFactor: _barHeight(i),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.railAccent.withValues(
                                    alpha: 0.35 + 0.65 * _barHeight(i),
                                  ),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SizedBox(height: side * 0.06),
                Text(
                  'AWAKEN',
                  style: text.headlineMedium?.copyWith(
                    color: AppColors.railInk,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                    height: 1,
                    fontSize: side * 0.11,
                  ),
                ),
                Text(
                  'RADIO',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.railAccent,
                    fontWeight: FontWeight.w700,
                    letterSpacing: side * 0.03,
                    fontSize: side * 0.055,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// A still waveform at rest; a moving one while listening.
  double _barHeight(int i) {
    const List<double> rest = [
      .30,
      .55,
      .42,
      .70,
      .48,
      .85,
      .60,
      .38,
      .75,
      .52,
      .66,
      .40,
      .58,
      .34,
    ];
    if (!_bars.isAnimating) return rest[i];
    final double t = _bars.value * 2 * math.pi;
    final double wave = 0.5 + 0.5 * math.sin(t * (1 + (i % 4) * 0.5) + i * 0.9);
    return (0.2 + 0.8 * (0.6 * wave + 0.4 * rest[i])).clamp(0.12, 1.0);
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.now});

  final RadioNow? now;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final RadioNow? now = this.now;
    final bool live = now?.kind.isLive ?? false;
    final Color colour = live ? AppColors.onAirLight : scheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: now == null || now.kind == RadioOnAirKind.off
                ? scheme.outline
                : colour,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          (now == null ? 'Tuning in…' : radioStatusLine(now)).toUpperCase(),
          style: text.labelMedium?.copyWith(
            color: now == null || now.kind == RadioOnAirKind.off
                ? scheme.onSurfaceVariant
                : colour,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

/// A podcast-style scrubber line. Programmes with a length show how far in
/// they are; live and the rotation sit at the live edge.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.progress,
    required this.live,
    required this.left,
    required this.right,
  });

  final double? progress;
  final bool live;
  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double value = progress ?? (live ? 1 : 0);
    final Color fill = live ? AppColors.onAirLight : scheme.primary;
    return Semantics(
      label: progress == null
          ? (live ? 'Live' : 'Not playing')
          : '${(value * 100).round()} percent through',
      child: Column(
        children: [
          SizedBox(
            height: 14,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double width = constraints.maxWidth;
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Container(
                      height: 4,
                      width: width * value,
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    if (progress != null || live)
                      Positioned(
                        left: (width * value - 7).clamp(0, width - 14),
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: fill,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: scheme.surface,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Text(
                left,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                right,
                style: text.labelSmall?.copyWith(
                  color: right == 'LIVE'
                      ? AppColors.onAirLight
                      : scheme.onSurfaceVariant,
                  fontWeight: right == 'LIVE'
                      ? FontWeight.w800
                      : FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The next seven days as an episode list: each programme a row with its
/// time tile, name, description and length; the one on now is marked.
class _Episodes extends StatelessWidget {
  const _Episodes({required this.entries, required this.onNowId});

  final List<RadioScheduleEntry> entries;
  final String? onNowId;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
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
            bottom: AppSpacing.sm,
          ),
          child: Text(
            (i == 0
                    ? 'Today'
                    : (i == 1 ? 'Tomorrow' : _weekdays[day.weekday % 7]))
                .toUpperCase(),
            style: text.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
      );
      for (final RadioScheduleEntry entry in airing) {
        children.add(
          _EpisodeRow(entry: entry, onNow: i == 0 && entry.id == onNowId),
        );
      }
    }
    if (children.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Text(
            entries.isEmpty
                ? 'Worship and teaching play around the clock. Programmes at set times will show here.'
                : 'No set programmes in the next seven days. Worship and teaching play around the clock.',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({required this.entry, required this.onNow});

  final RadioScheduleEntry entry;
  final bool onNow;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Duration? length = entry.length;
    final String meta = [
      if (entry.isLive) 'Live',
      if (length != null)
        length.inMinutes >= 60
            ? '${length.inHours} h${length.inMinutes % 60 == 0 ? '' : ' ${length.inMinutes % 60} min'}'
            : '${length.inMinutes} min',
      if (entry.airDate == null) 'Every week',
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: onNow
            ? scheme.primaryContainer.withValues(alpha: 0.5)
            : scheme.surfaceContainer,
        borderRadius: AppRadii.cardSmRadius,
        border: onNow
            ? Border.all(color: scheme.primary.withValues(alpha: 0.5))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: entry.isLive ? AppColors.onAirLight : AppColors.railOlive,
              borderRadius: AppRadii.thumbRadius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  entry.isLive ? LucideIcons.mic : LucideIcons.audioLines,
                  size: 16,
                  color: entry.isLive ? Colors.white : AppColors.railAccent,
                ),
                const SizedBox(height: 4),
                Text(
                  _time(context, entry.startMinutes),
                  style: text.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (onNow)
                  Text(
                    'ON NOW',
                    style: text.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                Text(
                  entry.title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if ((entry.description ?? '').isNotEmpty)
                  Text(
                    entry.description!,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
