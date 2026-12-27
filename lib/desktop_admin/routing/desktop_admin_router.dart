import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/routing/admin_router.dart';
import '../../core/routing/admin_routes.dart';
import '../../core/routing/go_router_refresh_stream.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/profile/presentation/providers/current_profile_provider.dart';
import '../modules/bible_study/bible_study_desktop_screen.dart';
import '../modules/church_settings/church_settings_desktop_screen.dart';
import '../modules/dashboard/dashboard_desktop_screen.dart';
import '../modules/events/events_desktop_screen.dart';
import '../modules/giving/giving_desktop_screen.dart';
import '../modules/guide/programme_guide.dart';
import '../modules/live_tv/live_tv_desktop_screen.dart';
import '../modules/prayer/prayer_desktop_screen.dart';
import '../modules/prayer_watch/prayer_watch_screen.dart';
import '../modules/producer/studio_desktop_screen.dart';
import '../modules/prophetic_seed/prophetic_seed_desktop_screen.dart';
import '../modules/radio/radio_desktop_screen.dart';
import '../modules/reports/reports_desktop_screen.dart';
import '../modules/sermons/sermons_desktop_screen.dart';
import '../modules/taxonomy/taxonomy_desktop_screen.dart';
import '../modules/testimonies/testimonies_desktop_screen.dart';
import '../modules/users/users_desktop_screen.dart';
import '../shell/desktop_shell_scaffold.dart';

part 'desktop_admin_router.g.dart';

/// Every signed-in page shares one [DesktopShellScaffold]: the sidebar and
/// header stay put and only the page area changes, with no page animation.
ShellRoute desktopShellRoute(List<RouteBase> pages) => ShellRoute(
  builder: (context, state, child) => DesktopShellScaffold(body: child),
  routes: pages,
);

/// One page inside the shell, shown at once (no slide or fade).
GoRoute desktopPage(String path, Widget page) => GoRoute(
  path: path,
  pageBuilder: (context, state) => NoTransitionPage<void>(key: state.pageKey, child: page),
);

/// The Windows desktop admin app's own `GoRouter` — a different route tree
/// from [adminRouter] (desktop screens instead of mobile ones, wrapped in
/// [DesktopShellScaffold] instead of each owning its own `Scaffold`), but
/// the exact same [adminRouteRedirect] auth/role gate, since both apps
/// must enforce that identically.
@Riverpod(keepAlive: true)
GoRouter desktopAdminRouter(Ref ref) {
  final refreshStream = GoRouterRefreshStream<AuthStatus>(
    ref.watch(authRepositoryProvider).authStateChanges,
    initialValue: const AuthStatus.unknown(),
  );
  ref
    ..onDispose(refreshStream.dispose)
    ..listen(currentProfileProvider, (_, _) => refreshStream.refresh());

  return GoRouter(
    initialLocation: AdminRoutes.home,
    refreshListenable: refreshStream,
    redirect: (context, state) => adminRouteRedirect(
      ref: ref,
      refreshStream: refreshStream,
      state: state,
    ),
    routes: [
      GoRoute(
        path: AdminRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AdminRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AdminRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      desktopShellRoute([
        desktopPage(AdminRoutes.home, const DashboardDesktopScreen()),
        desktopPage(AdminRoutes.taxonomy, const TaxonomyDesktopScreen()),
        desktopPage(AdminRoutes.users, const UsersDesktopScreen()),
        desktopPage(AdminRoutes.sermons, const SermonsDesktopScreen()),
        desktopPage(AdminRoutes.settings, const ChurchSettingsDesktopScreen()),
        desktopPage(AdminRoutes.bibleStudy, const BibleStudyDesktopScreen()),
        desktopPage(AdminRoutes.giving, const GivingDesktopScreen()),
        desktopPage(AdminRoutes.propheticSeed, const PropheticSeedDesktopScreen()),
        desktopPage(AdminRoutes.prayer, const PrayerDesktopScreen()),
        desktopPage(AdminRoutes.prayerWatch, const PrayerWatchScreen()),
        desktopPage(AdminRoutes.events, const EventsDesktopScreen()),
        desktopPage(AdminRoutes.testimonies, const TestimoniesDesktopScreen()),
        desktopPage(AdminRoutes.reports, const ReportsDesktopScreen()),
        desktopPage(AdminRoutes.liveStream, const LiveTvDesktopScreen()),
        desktopPage(AdminRoutes.guide, const ProgrammeGuide()),
        desktopPage(AdminRoutes.radio, const RadioDesktopScreen()),
        desktopPage(AdminRoutes.studio, const StudioDesktopScreen()),
      ]),
    ],
    errorBuilder: (context, state) => DesktopShellScaffold(
      body: Center(
        child: Text(
          'Not built yet: ${state.uri.path}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ),
  );
}
