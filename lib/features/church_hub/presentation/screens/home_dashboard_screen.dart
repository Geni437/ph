import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/env.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/brand_art.dart';
import '../../../bible_study/domain/entities/course_progress.dart';
import '../../../bible_study/presentation/providers/course_progress_provider.dart';
import '../../../events/domain/entities/church_event.dart';
import '../../../events/presentation/event_dates.dart';
import '../../../events/presentation/providers/events_providers.dart';
import '../../../events/presentation/widgets/event_card.dart';
import '../../../live_church/presentation/widgets/continue_watching_row.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../../testimonies/domain/entities/testimony.dart';
import '../../../testimonies/presentation/providers/testimonies_providers.dart';
import '../../../testimonies/presentation/widgets/testimony_card.dart';
import '../../../radio/presentation/widgets/radio_widgets.dart';
import '../../domain/entities/live_tv_segment.dart';
import '../../domain/entities/service_time.dart';
import '../providers/featured_sermon_provider.dart';
import '../providers/live_tv_segments_provider.dart';
import '../providers/service_times_provider.dart';
import '../widgets/follow_ministry_section.dart';

const List<String> _days = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

String _time(String raw) {
  final List<String> parts = raw.split(':');
  return '${parts[0].padLeft(2, '0')}:${parts.length > 1 ? parts[1] : '00'}';
}

/// When [service] next starts after [now].
DateTime _nextStart(ServiceTime service, DateTime now) {
  final List<String> parts = service.startTime.split(':');
  final int hour = int.tryParse(parts[0]) ?? 0;
  final int minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  final int target = service.dayOfWeek == 0
      ? DateTime.sunday
      : service.dayOfWeek;
  final int ahead = (target - now.weekday + 7) % 7;
  DateTime start = DateTime(now.year, now.month, now.day + ahead, hour, minute);
  if (start.isBefore(now)) start = start.add(const Duration(days: 7));
  return start;
}

String _whenLabel(DateTime start, DateTime now) {
  final int days = DateTime(
    start.year,
    start.month,
    start.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  return switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    _ => 'In $days days',
  };
}

/// The Home tab: a greeting, what's on now (or next), then the week's
/// services and the member's own threads (watching, Bible, plan).
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(currentProfileProvider)
      ..invalidate(liveTvSegmentsProvider)
      ..invalidate(serviceTimesProvider)
      ..invalidate(featuredSermonProvider)
      ..invalidate(courseProgressProvider)
      ..invalidate(upcomingEventsProvider)
      ..invalidate(publishedTestimoniesProvider);
    await Future.wait<void>([
      ref.read(liveTvSegmentsProvider.future),
      ref.read(serviceTimesProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            top: AppSpacing.md,
            bottom: AppSpacing.xxxl,
          ),
          children: [
            const _Gutter(child: _HomeHeader()),
            const SizedBox(height: AppSpacing.xl),
            const _Gutter(child: _OnNowCard()),
            const SizedBox(height: AppSpacing.md),
            if (Env.isMediaServerConfigured) ...[
              const _Gutter(child: RadioHomeRow()),
              const SizedBox(height: AppSpacing.md),
            ],
            const _Gutter(child: _PropheticSeedRow()),
            const SizedBox(height: AppSpacing.xxxl),
            // This week: services, what you were watching, your Bible and
            // plan, and prayer. Church events have their own section below.
            const _Gutter(child: _SectionTitle('This week')),
            const SizedBox(height: AppSpacing.md),
            const _WeekRow(),
            ContinueWatchingRow(
              onTapSermon: (sermonId) =>
                  context.push(AppRoutes.sermonDetail(sermonId)),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Gutter(child: _GrowRow()),
            const SizedBox(height: AppSpacing.sm),
            const _Gutter(child: _PrayerCard()),
            const _EventsSection(),
            const _TestimoniesSection(),
            const SizedBox(height: AppSpacing.xxxl),
            const _Gutter(child: _SectionTitle('Follow the ministry')),
            const SizedBox(height: AppSpacing.md),
            const _Gutter(child: FollowMinistrySection()),
          ],
        ),
      ),
    );
  }
}

class _Gutter extends StatelessWidget {
  const _Gutter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    child: child,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
    ),
  );
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? name = ref
        .watch(currentProfileProvider)
        .value
        ?.displayName
        .trim();
    final String? avatarUrl = ref
        .watch(currentProfileProvider)
        .value
        ?.avatarUrl;
    final int hour = DateTime.now().hour;
    final String greeting = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    final String firstName = (name == null || name.isEmpty)
        ? ''
        : name.split(RegExp(r'\s+')).first;
    final String initials = firstName.isEmpty
        ? ''
        : firstName.substring(0, 1).toUpperCase();

    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Your profile',
          child: InkWell(
            onTap: () => context.push(AppRoutes.profile),
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: scheme.primaryContainer,
              foregroundImage: avatarUrl == null
                  ? null
                  : NetworkImage(avatarUrl),
              child: initials.isEmpty
                  ? Icon(
                      LucideIcons.user,
                      size: 22,
                      color: scheme.onPrimaryContainer,
                    )
                  : Text(
                      initials,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                greeting,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                firstName.isEmpty ? 'Welcome home' : firstName,
                style: text.headlineSmall?.copyWith(fontSize: 24),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Search messages',
          onPressed: () => context.go(AppRoutes.sermons),
          style: IconButton.styleFrom(
            backgroundColor: scheme.surfaceContainer,
            fixedSize: const Size(48, 48),
          ),
          icon: Icon(LucideIcons.search, size: 20, color: scheme.onSurface),
        ),
      ],
    );
  }
}

/// The live service when one is on; otherwise the next service in the
/// week, with the 24/7 channel one tap away.
class _OnNowCard extends ConsumerWidget {
  const _OnNowCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final LiveTvSegment? live = ref
        .watch(liveTvSegmentsProvider)
        .value
        ?.where((s) => s.isLive)
        .firstOrNull;
    final List<ServiceTime> services =
        ref.watch(serviceTimesProvider).value ?? const [];
    final DateTime now = DateTime.now();
    final ServiceTime? next = services.isEmpty
        ? null
        : (services.toList()..sort(
                (a, b) => _nextStart(a, now).compareTo(_nextStart(b, now)),
              ))
              .first;

    final String status;
    final String title;
    final String meta;
    final String action;
    if (live != null) {
      status = 'Live now';
      title = (live.title?.trim().isNotEmpty ?? false)
          ? live.title!.trim()
          : 'Live service';
      meta = 'Join the church online, chat and take notes';
      action = 'Watch now';
    } else if (next != null) {
      final DateTime start = _nextStart(next, now);
      status = _whenLabel(start, now);
      title = next.label;
      meta = [
        '${_days[next.dayOfWeek]} ${_time(next.startTime)}',
        if (next.location?.trim().isNotEmpty ?? false) next.location!.trim(),
      ].join(' · ');
      action = 'Watch Awaken TV';
    } else {
      status = 'Awaken TV';
      title = 'Sermons and worship, all day';
      meta = 'The 24/7 channel plays between services';
      action = 'Watch now';
    }

    const Color ink = AppColors.darkText;
    return Semantics(
      button: true,
      label: '$status. $title. $meta. $action',
      excludeSemantics: true,
      child: BackgroundCard(
        background: CardBackground.liveStream,
        alignment: const Alignment(0.35, 0),
        borderRadius: AppRadii.cardRadius,
        scrim: const Color(0xD90A2413),
        onTap: () => context.push(AppRoutes.live),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusPill(label: status, live: live != null),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.headlineSmall?.copyWith(
                  color: ink,
                  fontSize: 24,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                meta,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(
                  color: ink.withValues(alpha: 0.86),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: ink,
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm + 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.play,
                        size: 16,
                        color: AppColors.lightText,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        action,
                        style: text.labelLarge?.copyWith(
                          color: AppColors.lightText,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.live});

  final String label;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: live
            ? AppColors.onAirLight
            : AppColors.darkText.withValues(alpha: 0.18),
        borderRadius: AppRadii.pillRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (live) ...[
              const Icon(Icons.circle, size: 8, color: AppColors.darkText),
              const SizedBox(width: AppSpacing.xs + 2),
            ],
            Text(
              label,
              style:
                  Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(
                    color: AppColors.darkText,
                    letterSpacing: 0.2,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Prophetic Seed campaign, as one row rather than a second hero.
class _PropheticSeedRow extends StatelessWidget {
  const _PropheticSeedRow();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return BackgroundCard(
      background: CardBackground.propheticSeed,
      scrim: const Color(0xCC0A2413),
      onTap: () => context.push(AppRoutes.propheticSeed),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            const BrandTile(BrandIcon.propheticSeed, size: 52),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Prophetic Seed 2026',
                    style: text.titleSmall?.copyWith(color: AppColors.darkText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sow your seed of faith for the new year',
                    style: text.bodySmall?.copyWith(
                      color: AppColors.darkText.withValues(alpha: 0.86),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: AppColors.darkText,
            ),
          ],
        ),
      ),
    );
  }
}

/// The week's services as a horizontal row (events have their own
/// section, so they are not repeated here).
class _WeekRow extends ConsumerWidget {
  const _WeekRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<ServiceTime>? services = ref.watch(serviceTimesProvider).value;
    if (services == null) return const SizedBox(height: 172);
    final DateTime now = DateTime.now();
    final List<ServiceTime> sorted = [...services]..sort((a, b) => _nextStart(a, now).compareTo(_nextStart(b, now)));
    if (sorted.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Text(
          'Service times will appear here.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return SizedBox(
      height: 172,
      child: ListView.separated(
        key: const ValueKey('home-week'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: sorted.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) => _ServiceCard(service: sorted[index]),
      ),
    );
  }
}

/// Upcoming church events (the next five) as a horizontal row, with
/// "See all". Hidden while nothing is planned.
class _EventsSection extends ConsumerWidget {
  const _EventsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ChurchEvent> events = ref.watch(upcomingEventsProvider).value ?? const [];
    if (events.isEmpty) return const SizedBox.shrink();
    final List<ChurchEvent> next = events.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xxxl),
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xl, right: AppSpacing.md),
          child: Row(
            children: [
              const Expanded(child: _SectionTitle('Events')),
              TextButton(
                key: const ValueKey('home-events-see-all'),
                onPressed: () => context.push(AppRoutes.events),
                child: const Text('See all'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 172,
          child: ListView.separated(
            key: const ValueKey('home-events'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            itemCount: next.length,
            separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) => _EventWeekCard(
              event: next[index],
              onTap: () => context.push(AppRoutes.eventDetail(next[index].id)),
            ),
          ),
        ),
      ],
    );
  }
}

/// A church event card on Home: same shape as the service cards, with
/// the event's cover (or the community art) fading into the cream panel.
class _EventWeekCard extends StatelessWidget {
  const _EventWeekCard({required this.event, required this.onTap});

  final ChurchEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    const Color ink = AppColors.lightText;
    const Color cream = Color(0xFFF2E9D8);
    final String? place = event.place;
    return Semantics(
      button: true,
      label: '${event.title}, ${dayBadge(event.startsAt)}${place == null ? '' : ', $place'}',
      excludeSemantics: true,
      child: Material(
        color: cream,
        borderRadius: AppRadii.cardSmRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 232,
            child: Stack(
              children: [
                Positioned(left: 0, right: 0, top: 0, height: 120, child: EventCover(event: event)),
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 72,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00F2E9D8), cream],
                      ),
                    ),
                  ),
                ),
                Positioned(left: AppSpacing.sm, top: AppSpacing.sm, child: EventDayBadge(startsAt: event.startsAt)),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: text.titleSmall?.copyWith(color: ink, fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (place != null)
                        Text(
                          place,
                          style: text.bodySmall?.copyWith(color: ink.withValues(alpha: 0.72)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One service as an event card: its illustration on top fading into a
/// cream panel with the name, and the day and time on a badge.
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final ServiceTime service;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    const Color ink = AppColors.lightText;
    final String? location = service.location?.trim();
    return Semantics(
      label:
          '${service.label}, ${_days[service.dayOfWeek]} ${_time(service.startTime)}'
          '${location == null || location.isEmpty ? '' : ', $location'}',
      excludeSemantics: true,
      child: Container(
        width: 232,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AppRadii.cardSmRadius,
          color: const Color(0xFFF2E9D8),
          image: DecorationImage(
            image: AssetImage(CardBackground.forService(service.label).asset),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: AppSpacing.sm,
              top: AppSpacing.sm,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: 4),
                  child: Text(
                    '${_days[service.dayOfWeek].substring(0, 3).toUpperCase()} · ${_time(service.startTime)}',
                    style: text.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.label,
                    style: text.titleSmall?.copyWith(color: ink, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (location != null && location.isNotEmpty)
                    Text(
                      location,
                      style: text.bodySmall?.copyWith(color: ink.withValues(alpha: 0.72)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

/// Bible and the member's current study plan.
class _GrowRow extends ConsumerWidget {
  const _GrowRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<CourseProgress> progress = ref.watch(courseProgressProvider);
    final CourseProgress? current =
        progress
            .where((p) => p.completedLessons < p.totalLessons)
            .firstOrNull ??
        progress.firstOrNull;
    final String planSubtitle = current == null
        ? 'Start a plan'
        : 'Day ${current.completedLessons + 1} · ${current.course.title}';

    return Row(
      children: [
        Expanded(
          child: _GrowTile(
            icon: BrandIcon.bible,
            title: 'Bible',
            subtitle: 'Read, listen, offline',
            background: CardBackground.bible,
            onTap: () => context.go(AppRoutes.bible),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _GrowTile(
            icon: BrandIcon.studyPlan,
            title: 'Study plan',
            subtitle: planSubtitle,
            background: CardBackground.studyPlan,
            onTap: () => context.go(AppRoutes.bibleStudy),
          ),
        ),
      ],
    );
  }
}

class _GrowTile extends StatelessWidget {
  const _GrowTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.onTap,
  });

  final BrandIcon icon;
  final String title;
  final String subtitle;
  final CardBackground background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return BackgroundCard(
      background: background,
      alignment: Alignment.center,
      onTap: onTap,
      child: Container(
        height: 126,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            BrandGlyph(icon, size: 42),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: text.titleSmall?.copyWith(
                    color: AppColors.darkText,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.darkText.withValues(alpha: 0.86),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Prayer: ask for prayer and pray for one another, as one row like the
/// Prophetic Seed row.
class _PrayerCard extends StatelessWidget {
  const _PrayerCard();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return BackgroundCard(
      background: CardBackground.community,
      scrim: const Color(0xB30A2413),
      onTap: () => context.push(AppRoutes.prayer),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            const BrandTile(BrandIcon.prayer, size: 52),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Prayer', style: text.titleSmall?.copyWith(color: AppColors.darkText)),
                  const SizedBox(height: 2),
                  Text(
                    'Pray with the church',
                    style: text.bodySmall?.copyWith(color: AppColors.darkText.withValues(alpha: 0.86)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.darkText),
          ],
        ),
      ),
    );
  }
}

/// The latest five testimonies as a horizontal row, with "See all". Hidden
/// until the church has published one.
class _TestimoniesSection extends ConsumerWidget {
  const _TestimoniesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Testimony> items = ref.watch(publishedTestimoniesProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    final List<Testimony> latest = items.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xxxl),
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xl, right: AppSpacing.md),
          child: Row(
            children: [
              const Expanded(child: _SectionTitle('Testimonies')),
              TextButton(onPressed: () => context.push(AppRoutes.testimonies), child: const Text('See all')),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 172,
          child: ListView.separated(
            key: const ValueKey('home-testimonies'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            itemCount: latest.length,
            separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) => TestimonyHomeCard(
              testimony: latest[index],
              onTap: () => context.push(AppRoutes.testimonyDetail(latest[index].id)),
            ),
          ),
        ),
      ],
    );
  }
}
