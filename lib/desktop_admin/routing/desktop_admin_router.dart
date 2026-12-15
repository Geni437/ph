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
import '../modules/giving/giving_desktop_screen.dart';
import '../modules/guide/programme_guide.dart';
import '../modules/live_tv/live_tv_desktop_screen.dart';
import '../modules/producer/studio_desktop_screen.dart';
import '../modules/events/events_desktop_screen.dart';
import '../modules/testimonies/testimonies_desktop_screen.dart';
import '../modules/prayer/prayer_desktop_screen.dart';
import '../modules/prophetic_seed/prophetic_seed_desktop_screen.dart';
import '../modules/radio/radio_desktop_screen.dart';
import '../modules/reports/reports_desktop_screen.dart';
import '../modules/sermons/sermons_desktop_screen.dart';
import '../modules/taxonomy/taxonomy_desktop_screen.dart';
import '../modules/users/users_desktop_screen.dart';
import '../shell/desktop_shell_scaffold.dart';

part 'desktop_admin_router.g.dart';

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
      GoRoute(
        path: AdminRoutes.home,
        builder: (context, state) => const DesktopShellScaffold(
          body: DashboardDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.taxonomy,
        builder: (context, state) => const DesktopShellScaffold(
          body: TaxonomyDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.users,
        builder: (context, state) => const DesktopShellScaffold(
          body: UsersDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.sermons,
        builder: (context, state) => const DesktopShellScaffold(
          body: SermonsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.settings,
        builder: (context, state) => const DesktopShellScaffold(
          body: ChurchSettingsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.bibleStudy,
        builder: (context, state) => const DesktopShellScaffold(
          body: BibleStudyDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.giving,
        builder: (context, state) => const DesktopShellScaffold(
          body: GivingDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.propheticSeed,
        builder: (context, state) => const DesktopShellScaffold(
          body: PropheticSeedDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.prayer,
        builder: (context, state) => const DesktopShellScaffold(
          body: PrayerDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.events,
        builder: (context, state) => const DesktopShellScaffold(
          body: EventsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.testimonies,
        builder: (context, state) => const DesktopShellScaffold(
          body: TestimoniesDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.reports,
        builder: (context, state) => const DesktopShellScaffold(
          body: ReportsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.liveStream,
        builder: (context, state) => const DesktopShellScaffold(
          body: LiveTvDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.guide,
        builder: (context, state) => const DesktopShellScaffold(
          body: ProgrammeGuide(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.radio,
        builder: (context, state) => const DesktopShellScaffold(
          body: RadioDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.studio,
        builder: (context, state) => const DesktopShellScaffold(
          body: StudioDesktopScreen(),
        ),
      ),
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
