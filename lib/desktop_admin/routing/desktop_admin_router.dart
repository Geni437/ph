import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/routing/admin_router.dart';
import '../../core/routing/admin_routes.dart';
import '../../core/routing/go_router_refresh_stream.dart';
import '../../features/admin_console/domain/group_call_prefill.dart';
import '../../features/admin_console/presentation/screens/group_call_admin_detail_screen.dart';
import '../../features/admin_console/presentation/screens/group_call_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/video_calls_admin_screen.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/dream_journal/presentation/screens/dream_review_screen.dart';
import '../../features/live_calls/domain/entities/group_call.dart';
import '../../features/live_calls/presentation/screens/in_call_args.dart';
import '../../features/live_calls/presentation/screens/in_call_screen.dart';
import '../../features/ministries/presentation/screens/ministries_screen.dart';
import '../../features/ministries/presentation/screens/ministry_detail_screen.dart';
import '../../features/ministries/presentation/screens/ministry_members_screen.dart';
import '../../features/prayer_requests/presentation/screens/prayer_requests_review_screen.dart';
import '../../features/prayer_wall/presentation/screens/prayer_wall_screen.dart';
import '../../features/profile/presentation/providers/current_profile_provider.dart';
import '../../features/testimony_tracker/presentation/screens/testimony_review_screen.dart';
import '../modules/announcements/announcements_desktop_screen.dart';
import '../modules/approvals/approvals_desktop_screen.dart';
import '../modules/bible_study/bible_study_desktop_screen.dart';
import '../modules/church_settings/church_settings_desktop_screen.dart';
import '../modules/dashboard/dashboard_desktop_screen.dart';
import '../modules/events/events_desktop_screen.dart';
import '../modules/giving/giving_desktop_screen.dart';
import '../modules/live_tv/live_tv_desktop_screen.dart';
import '../modules/ministries/ministries_desktop_screen.dart';
import '../modules/notifications/notifications_desktop_screen.dart';
import '../modules/prophetic_content/prophetic_content_desktop_screen.dart';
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
///
/// Module routes are added incrementally as each is migrated to a real
/// desktop screen — until then, `desktopNavItems` entries with no route
/// registered here simply hit `errorBuilder` below.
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
        path: AdminRoutes.events,
        builder: (context, state) => const DesktopShellScaffold(
          body: EventsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.announcements,
        builder: (context, state) => const DesktopShellScaffold(
          body: AnnouncementsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.ministries,
        builder: (context, state) => const DesktopShellScaffold(
          body: MinistriesDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.prophetic,
        builder: (context, state) => const DesktopShellScaffold(
          body: PropheticContentDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.notifications,
        builder: (context, state) => const DesktopShellScaffold(
          body: NotificationsDesktopScreen(),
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
        path: AdminRoutes.approvals,
        builder: (context, state) => const DesktopShellScaffold(
          body: ApprovalsDesktopScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.approvalsPrayerRequests,
        builder: (context, state) => const DesktopShellScaffold(
          body: PrayerRequestsReviewScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.approvalsDreamJournal,
        builder: (context, state) => const DesktopShellScaffold(
          body: DreamReviewScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.approvalsTestimonies,
        builder: (context, state) => const DesktopShellScaffold(
          body: TestimonyReviewScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.approvalsPrayerWall,
        builder: (context, state) => const DesktopShellScaffold(
          body: PrayerWallScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.approvalsMinistries,
        builder: (context, state) => const DesktopShellScaffold(
          body: MinistriesScreen(),
        ),
        routes: [
          GoRoute(
            path: ':ministryId',
            builder: (context, state) => DesktopShellScaffold(
              body: MinistryDetailScreen(
                ministryId: state.pathParameters['ministryId']!,
              ),
            ),
            routes: [
              GoRoute(
                path: 'members',
                builder: (context, state) => DesktopShellScaffold(
                  body: MinistryMembersScreen(
                    ministryId: state.pathParameters['ministryId']!,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.videoCalls,
        builder: (context, state) => const DesktopShellScaffold(
          body: VideoCallsAdminScreen(),
        ),
      ),
      GoRoute(
        path: AdminRoutes.videoCallGroupNew,
        builder: (context, state) => DesktopShellScaffold(
          body: GroupCallAdminFormScreen(
            prefill: state.extra as GroupCallPrefill?,
          ),
        ),
      ),
      GoRoute(
        path: '/video-calls/groups/:groupCallId/edit',
        builder: (context, state) => DesktopShellScaffold(
          body: GroupCallAdminFormScreen(
            existingGroupCall: state.extra as GroupCall?,
          ),
        ),
      ),
      GoRoute(
        path: '/video-calls/groups/:groupCallId',
        builder: (context, state) => DesktopShellScaffold(
          body: GroupCallAdminDetailScreen(
            groupCallId: state.pathParameters['groupCallId']!,
          ),
        ),
      ),
      GoRoute(
        path: AdminRoutes.videoCallInProgress,
        builder: (context, state) =>
            InCallScreen(args: state.extra! as InCallArgs),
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
