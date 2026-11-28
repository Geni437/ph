import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../bible_study/domain/entities/course_progress.dart';
import '../../../bible_study/presentation/providers/course_progress_provider.dart';
import '../../../live_church/presentation/widgets/continue_watching_row.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../providers/featured_sermon_provider.dart';
import '../providers/live_tv_segments_provider.dart';
import '../providers/service_times_provider.dart';
import '../widgets/follow_ministry_section.dart';
import '../widgets/live_stream_banner.dart';
import '../widgets/weekly_services_grid.dart';

/// The Home tab — per design-handoff/DESIGN_SPEC.md §5.1, rebuilt pixel
/// -exact against the reference prototype (reference/screens/Main.html):
/// header (logo/greeting/search), live hero, Weekly services, Continue
/// watching, Grow this week, Follow the ministry.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(currentProfileProvider)
      ..invalidate(liveTvSegmentsProvider)
      ..invalidate(serviceTimesProvider)
      ..invalidate(featuredSermonProvider)
      ..invalidate(courseProgressProvider);
    await Future.wait<void>([
      ref.read(currentProfileProvider.future),
      ref.read(liveTvSegmentsProvider.future),
      ref.read(serviceTimesProvider.future),
      ref.read(featuredSermonProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xxxl,
            AppSpacing.lg,
            AppSpacing.massive,
          ),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HomeHeader(),
              const SizedBox(height: AppSpacing.xxl),
              const LiveStreamBanner(),
              const SizedBox(height: AppSpacing.xxl),
              const _PropheticSeedBanner(),
              const SizedBox(height: AppSpacing.xxl),
              Text('Weekly services', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              const WeeklyServicesGrid(),
              const SizedBox(height: AppSpacing.xxl),
              ContinueWatchingRow(
                onTapSermon: (sermonId) =>
                    context.push(AppRoutes.sermonDetail(sermonId)),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text('Grow this week', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              const _GrowThisWeekRow(),
              const SizedBox(height: AppSpacing.xxl),
              Text('Follow the ministry', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              const FollowMinistrySection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        // The spec's header has no account-access affordance anywhere in
        // the app, but sign-out/theme need to live somewhere — tapping
        // the logo (not a new visible element) opens Profile, rather
        // than repurposing the literal search button below.
        Tooltip(
          message: 'Account',
          child: InkWell(
            onTap: () => context.push(AppRoutes.profile),
            customBorder: const CircleBorder(),
            child: Image.asset(
              'assets/branding/awaken_logo_icon.png',
              width: 52,
              height: 52,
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
                'Welcome home',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              Text(
                'Awaken City Church',
                style: Theme.of(context).textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => context.go(AppRoutes.sermons),
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surfaceContainer,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Icon(LucideIcons.search, size: 20, color: scheme.onSurface),
          ),
        ),
      ],
    );
  }
}

/// Entry point into the "My Prophetic Seed 2026" campaign screen — no
/// real banner art exists yet, so this uses its documented fallback
/// colour (#3A2A0E) as the actual background rather than a placeholder
/// `Image.asset` that would just 404.
class _PropheticSeedBanner extends StatelessWidget {
  const _PropheticSeedBanner();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(AppRoutes.propheticSeed),
      borderRadius: AppRadii.xlRadius,
      child: Container(
        constraints: const BoxConstraints(minHeight: 116),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF3A2A0E),
          borderRadius: AppRadii.xlRadius,
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '2026 → 2027 · NEW BEGINNINGS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.goldLight,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'My Prophetic Seed 2026',
              style: GoogleFonts.fraunces(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.goldLight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Sow your seed of faith for the new year',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFFE9D9B5),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Grow this week" — Bible (navySurfaceRaised) + Study plan
/// (navySurfaceWarm) cards, per design-handoff/DESIGN_SPEC.md §5.1.
class _GrowThisWeekRow extends ConsumerWidget {
  const _GrowThisWeekRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<CourseProgress> progress = ref.watch(courseProgressProvider);
    final CourseProgress? current = progress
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
            icon: LucideIcons.bookOpen,
            title: 'Bible',
            subtitle: 'Read, listen, offline',
            background: AppColors.navySurfaceRaised,
            subtitleColor: const Color(0xFFC9D3EC),
            onTap: () => context.go(AppRoutes.bible),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _GrowTile(
            icon: LucideIcons.calendarCheck,
            title: 'Study plan',
            subtitle: planSubtitle,
            background: AppColors.navySurfaceWarm,
            subtitleColor: const Color(0xFFE9D9B5),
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
    required this.subtitleColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color background;
  final Color subtitleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardRadius,
      child: Container(
        height: 128,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadii.cardRadius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 28, color: AppColors.goldLight),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: subtitleColor,
                    fontSize: 12,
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
