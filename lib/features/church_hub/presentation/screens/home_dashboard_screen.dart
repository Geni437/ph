import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/responsive_layout_builder.dart';
import '../../../../core/widgets/staggered_fade_slide_in.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../providers/announcements_provider.dart';
import '../providers/daily_declaration_provider.dart';
import '../providers/daily_verse_provider.dart';
import '../providers/featured_sermon_provider.dart';
import '../providers/live_stream_status_provider.dart';
import '../providers/prayer_focus_provider.dart';
import '../providers/service_times_provider.dart';
import '../providers/upcoming_events_provider.dart';
import '../widgets/announcements_section.dart';
import '../widgets/daily_content_cards.dart';
import '../widgets/featured_sermon_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/live_stream_banner.dart';
import '../widgets/next_event_card.dart';
import '../widgets/prayer_focus_card.dart';
import '../widgets/quick_access_grid.dart';
import '../widgets/service_times_card.dart';
import '../widgets/upcoming_events_section.dart';

/// The Home tab — the church's daily touchpoint. The account-level
/// controls (theme, sign out) and the full section directory that used
/// to live here now have their own homes on the Profile and More tabs,
/// leaving this screen focused purely on "what's happening today."
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(currentProfileProvider)
      ..invalidate(liveStreamStatusProvider)
      ..invalidate(dailyVerseProvider)
      ..invalidate(dailyDeclarationProvider)
      ..invalidate(prayerFocusProvider)
      ..invalidate(announcementsProvider)
      ..invalidate(serviceTimesProvider)
      ..invalidate(upcomingEventsProvider)
      ..invalidate(featuredSermonProvider);
    // Let every invalidated provider finish its re-fetch before the
    // RefreshIndicator's spinner disappears. Errors are swallowed here —
    // each card already shows its own error/retry state via
    // DashboardAsyncSection, so the refresh gesture itself doesn't need to
    // surface a failure a second time.
    await Future.wait<void>([
      ref.read(currentProfileProvider.future),
      ref.read(liveStreamStatusProvider.future),
      ref.read(dailyVerseProvider.future),
      ref.read(dailyDeclarationProvider.future),
      ref.read(prayerFocusProvider.future),
      ref.read(announcementsProvider.future),
      ref.read(serviceTimesProvider.future),
      ref.read(upcomingEventsProvider.future),
      ref.read(featuredSermonProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthStatus authStatus =
        ref.watch(authStateChangesProvider).value ?? const AuthStatus.unknown();

    // Session-restore window on cold start — defer fetching any dashboard
    // data until authentication has actually resolved.
    if (authStatus is! AuthStatusAuthenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PremiumScaffold(
      title: AppConfig.appName,
      large: true,
      leading: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: Image.asset(
          'assets/branding/awaken_logo.png',
          width: 28,
          height: 28,
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => context.push(AppRoutes.notifications),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ResponsiveLayoutBuilder(
          phone: (context) => const _DashboardBody(twoColumn: false),
          tablet: (context) => const _DashboardBody(twoColumn: true),
        ),
      ),
    );
  }
}

/// Section header style shared by "Quick access" and "Upcoming" — the
/// same small-muted-caps treatment `AnnouncementsSection` and
/// `UpcomingEventsSection` already use for their own internal headers,
/// per the 2026-08-17 design-token handoff.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.twoColumn});

  final bool twoColumn;

  @override
  Widget build(BuildContext context) {
    final content = twoColumn
        ? const _TwoColumnLayout()
        : const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggeredFadeSlideIn(index: 0, child: GreetingHeader()),
              StaggeredFadeSlideIn(index: 1, child: LiveStreamBanner()),
              StaggeredFadeSlideIn(index: 2, child: FeaturedSermonCard()),
              SizedBox(height: AppSpacing.lg),
              StaggeredFadeSlideIn(
                index: 3,
                child: _SectionLabel('Quick access'),
              ),
              StaggeredFadeSlideIn(index: 3, child: QuickAccessGrid()),
              SizedBox(height: AppSpacing.lg),
              StaggeredFadeSlideIn(index: 4, child: AnnouncementsSection()),
              SizedBox(height: AppSpacing.lg),
              StaggeredFadeSlideIn(index: 5, child: _SectionLabel('Upcoming')),
              StaggeredFadeSlideIn(index: 5, child: NextEventCard()),
              SizedBox(height: AppSpacing.xxl),
              Divider(),
              SizedBox(height: AppSpacing.md),
              StaggeredFadeSlideIn(index: 6, child: DailyVerseCard()),
              SizedBox(height: AppSpacing.md),
              StaggeredFadeSlideIn(index: 7, child: DailyDeclarationCard()),
              SizedBox(height: AppSpacing.md),
              StaggeredFadeSlideIn(index: 8, child: PrayerFocusCard()),
              SizedBox(height: AppSpacing.lg),
              StaggeredFadeSlideIn(index: 9, child: ServiceTimesCard()),
              SizedBox(height: AppSpacing.lg),
              StaggeredFadeSlideIn(
                index: 10,
                child: UpcomingEventsSection(),
              ),
              SizedBox(height: AppSpacing.lg),
            ],
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      physics: const AlwaysScrollableScrollPhysics(),
      child: content,
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  const _TwoColumnLayout();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StaggeredFadeSlideIn(index: 0, child: GreetingHeader()),
        StaggeredFadeSlideIn(index: 1, child: LiveStreamBanner()),
        StaggeredFadeSlideIn(index: 2, child: FeaturedSermonCard()),
        SizedBox(height: AppSpacing.lg),
        StaggeredFadeSlideIn(
          index: 3,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('Quick access'),
                    QuickAccessGrid(),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_SectionLabel('Upcoming'), NextEventCard()],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        StaggeredFadeSlideIn(index: 4, child: AnnouncementsSection()),
        SizedBox(height: AppSpacing.xxl),
        Divider(),
        SizedBox(height: AppSpacing.md),
        StaggeredFadeSlideIn(
          index: 5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: DailyVerseCard()),
              SizedBox(width: AppSpacing.md),
              Expanded(child: DailyDeclarationCard()),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md),
        StaggeredFadeSlideIn(
          index: 6,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: PrayerFocusCard()),
              SizedBox(width: AppSpacing.md),
              Expanded(flex: 2, child: ServiceTimesCard()),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        StaggeredFadeSlideIn(index: 7, child: UpcomingEventsSection()),
        SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
