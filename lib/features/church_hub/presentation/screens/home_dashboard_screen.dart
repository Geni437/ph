import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/theme_mode_provider.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/responsive_layout_builder.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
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
import '../widgets/navigation_cards_grid.dart';
import '../widgets/prayer_focus_card.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/service_times_card.dart';
import '../widgets/upcoming_events_section.dart';

/// The Church Hub dashboard — the real post-login home, replacing Phase 1's
/// placeholder `SplashScreen`.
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
        ref.watch(authStateChangesProvider).value ??
        const AuthStatus.unknown();

    // Session-restore window on cold start — defer fetching any dashboard
    // data until authentication has actually resolved.
    if (authStatus is! AuthStatusAuthenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final ThemeMode themeMode = ref.watch(appThemeModeProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: AppConfig.appName,
        leading: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: Image.asset(
            'assets/branding/awaken_logo.png',
            width: 32,
            height: 32,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle light/dark',
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: () =>
                ref.read(appThemeModeProvider.notifier).toggleLightDark(),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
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
              GreetingHeader(),
              LiveStreamBanner(),
              DailyVerseCard(),
              SizedBox(height: AppSpacing.md),
              DailyDeclarationCard(),
              SizedBox(height: AppSpacing.md),
              PrayerFocusCard(),
              SizedBox(height: AppSpacing.lg),
              QuickActionsRow(),
              SizedBox(height: AppSpacing.lg),
              AnnouncementsSection(),
              SizedBox(height: AppSpacing.lg),
              ServiceTimesCard(),
              SizedBox(height: AppSpacing.lg),
              UpcomingEventsSection(),
              SizedBox(height: AppSpacing.lg),
              FeaturedSermonCard(),
              SizedBox(height: AppSpacing.lg),
              NavigationCardsGrid(),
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
        GreetingHeader(),
        LiveStreamBanner(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: DailyVerseCard()),
            SizedBox(width: AppSpacing.md),
            Expanded(child: DailyDeclarationCard()),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: PrayerFocusCard()),
            SizedBox(width: AppSpacing.md),
            Expanded(flex: 2, child: ServiceTimesCard()),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        QuickActionsRow(),
        SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: AnnouncementsSection()),
            SizedBox(width: AppSpacing.md),
            Expanded(child: UpcomingEventsSection()),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        FeaturedSermonCard(),
        SizedBox(height: AppSpacing.lg),
        NavigationCardsGrid(),
      ],
    );
  }
}
