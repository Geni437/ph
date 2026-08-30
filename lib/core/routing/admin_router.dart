import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/admin_console/domain/catalog_table_spec.dart';
import '../../features/admin_console/domain/entities/app_notification.dart';
import '../../features/admin_console/domain/group_call_prefill.dart';
import '../../features/admin_console/presentation/screens/admin_approvals_screen.dart';
import '../../features/admin_console/presentation/screens/admin_catalog_form_screen.dart';
import '../../features/admin_console/presentation/screens/admin_catalog_list_screen.dart';
import '../../features/admin_console/presentation/screens/admin_giving_overview_screen.dart';
import '../../features/admin_console/presentation/screens/admin_home_screen.dart';
import '../../features/admin_console/presentation/screens/admin_settings_screen.dart';
import '../../features/admin_console/presentation/screens/announcement_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/announcements_admin_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_course_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_courses_admin_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_lesson_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_lessons_admin_screen.dart';
import '../../features/admin_console/presentation/screens/daily_content_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/event_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/events_admin_screen.dart';
import '../../features/admin_console/presentation/screens/fund_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/group_call_admin_detail_screen.dart';
import '../../features/admin_console/presentation/screens/group_call_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/live_stream_service_times_admin_screen.dart';
import '../../features/admin_console/presentation/screens/live_tv_program_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/ministries_admin_screen.dart';
import '../../features/admin_console/presentation/screens/ministry_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/notification_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/notifications_admin_screen.dart';
import '../../features/admin_console/presentation/screens/prayer_focus_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/prophetic_content_admin_screen.dart';
import '../../features/admin_console/presentation/screens/reports_admin_screen.dart';
import '../../features/admin_console/presentation/screens/sermon_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/sermons_admin_screen.dart';
import '../../features/admin_console/presentation/screens/service_time_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/users_admin_screen.dart';
import '../../features/admin_console/presentation/screens/video_calls_admin_screen.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/bible_study/domain/entities/bible_study_course.dart';
import '../../features/bible_study/domain/entities/bible_study_lesson.dart';
import '../../features/church_hub/domain/entities/announcement.dart';
import '../../features/church_hub/domain/entities/daily_content.dart';
import '../../features/church_hub/domain/entities/live_tv_program.dart';
import '../../features/church_hub/domain/entities/prayer_focus.dart';
import '../../features/church_hub/domain/entities/service_time.dart';
import '../../features/dream_journal/presentation/screens/dream_review_screen.dart';
import '../../features/events/domain/entities/event.dart';
import '../../features/giving/domain/entities/fund.dart';
import '../../features/live_calls/domain/entities/group_call.dart';
import '../../features/live_calls/presentation/screens/in_call_args.dart';
import '../../features/live_calls/presentation/screens/in_call_screen.dart';
import '../../features/live_church/domain/entities/sermon.dart';
import '../../features/ministries/domain/entities/ministry.dart';
import '../../features/ministries/presentation/screens/ministries_screen.dart';
import '../../features/ministries/presentation/screens/ministry_detail_screen.dart';
import '../../features/ministries/presentation/screens/ministry_members_screen.dart';
import '../../features/prayer_requests/presentation/screens/prayer_requests_review_screen.dart';
import '../../features/prayer_wall/presentation/screens/prayer_wall_screen.dart';
import '../../features/profile/domain/entities/profile.dart';
import '../../features/profile/presentation/providers/current_profile_provider.dart';
import '../../features/testimony_tracker/presentation/screens/testimony_review_screen.dart';
import 'admin_routes.dart';
import 'go_router_refresh_stream.dart';

part 'admin_router.g.dart';

const Set<String> _authRoutes = {
  AdminRoutes.login,
  AdminRoutes.forgotPassword,
};

CatalogTableSpec? _specForKey(String tableKey) {
  for (final spec in adminCatalogTables) {
    if (spec.tableKey == tableKey) return spec;
  }
  return null;
}

/// Shared by [adminRouter] and `desktopAdminRouter` — both apps enforce the
/// exact same auth/role gate, just over different route trees, so this
/// logic must live in one place rather than risk the two drifting apart.
String? adminRouteRedirect({
  required Ref ref,
  required GoRouterRefreshStream<AuthStatus> refreshStream,
  required GoRouterState state,
}) {
  final AuthStatus status = refreshStream.value;
  final bool onAuthRoute = _authRoutes.contains(state.matchedLocation);
  final bool onResetRoute = state.matchedLocation == AdminRoutes.resetPassword;
  final bool onHomeRoute = state.matchedLocation == AdminRoutes.home;

  switch (status) {
    case AuthStatusUnknown():
      return null;
    case AuthStatusUnauthenticated():
      if (!onAuthRoute && !onResetRoute) return AdminRoutes.login;
      return null;
    case AuthStatusAuthenticated():
      if (onAuthRoute) return AdminRoutes.home;
      // Defense in depth beyond RLS: a merely-authenticated, non-admin
      // session can only ever reach `/`, where `AdminHomeScreen` (or the
      // desktop shell's own equivalent) shows the access-denied view —
      // every other admin route (including while the profile is still
      // loading, so this fails closed rather than open) bounces back
      // there first.
      if (!onHomeRoute &&
          ref.read(currentProfileProvider).value?.role != UserRole.admin) {
        return AdminRoutes.home;
      }
      return null;
  }
}

/// The admin app's own router — a separate `GoRouter` instance from the
/// member app's `appRouterProvider`, with its own auth-redirect logic.
/// An authenticated-but-non-admin session lands on [AdminRoutes.home]
/// exactly like an admin does — `AdminHomeScreen` itself is what shows
/// the access-denied view there (see its own doc comment) — but every
/// *other* admin route redirects a non-admin back to home first, so the
/// UI for every admin capability (content authoring, the generic
/// catalog editor, role changes on `/users`) is never reachable by a
/// merely-authenticated member, not just gated by RLS on the eventual
/// write.
@Riverpod(keepAlive: true)
GoRouter adminRouter(Ref ref) {
  final refreshStream = GoRouterRefreshStream<AuthStatus>(
    ref.watch(authRepositoryProvider).authStateChanges,
    initialValue: const AuthStatus.unknown(),
  );
  // The profile's role isn't part of the auth-status stream above, so
  // `redirect` (which only re-runs when `refreshListenable` fires or
  // navigation happens) needs its own nudge once the role resolves or
  // changes — e.g. right after sign-in, while `currentProfileProvider`
  // is still loading, then again the moment it resolves.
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
        path: AdminRoutes.home,
        builder: (context, state) => const AdminHomeScreen(),
      ),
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
        path: AdminRoutes.approvals,
        builder: (context, state) => const AdminApprovalsScreen(),
      ),
      GoRoute(
        path: AdminRoutes.users,
        builder: (context, state) => const UsersAdminScreen(),
      ),
      GoRoute(
        path: AdminRoutes.notifications,
        builder: (context, state) => const NotificationsAdminScreen(),
        routes: [
          // Listed before ':notificationId' so '/notifications/new'
          // matches this literal route rather than being captured as a
          // notification id.
          GoRoute(
            path: 'new',
            builder: (context, state) => const NotificationAdminFormScreen(),
          ),
          GoRoute(
            path: ':notificationId',
            builder: (context, state) => NotificationAdminFormScreen(
              existingNotification: state.extra as AppNotification?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.settings,
        builder: (context, state) => const AdminSettingsScreen(),
      ),
      GoRoute(
        path: AdminRoutes.approvalsPrayerRequests,
        builder: (context, state) => const PrayerRequestsReviewScreen(),
      ),
      GoRoute(
        path: AdminRoutes.approvalsDreamJournal,
        builder: (context, state) => const DreamReviewScreen(),
      ),
      GoRoute(
        path: AdminRoutes.approvalsTestimonies,
        builder: (context, state) => const TestimonyReviewScreen(),
      ),
      GoRoute(
        path: AdminRoutes.approvalsPrayerWall,
        builder: (context, state) => const PrayerWallScreen(),
      ),
      GoRoute(
        path: AdminRoutes.approvalsMinistries,
        builder: (context, state) => const MinistriesScreen(),
        routes: [
          GoRoute(
            path: ':ministryId',
            builder: (context, state) => MinistryDetailScreen(
              ministryId: state.pathParameters['ministryId']!,
            ),
            routes: [
              GoRoute(
                path: 'members',
                builder: (context, state) => MinistryMembersScreen(
                  ministryId: state.pathParameters['ministryId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.giving,
        builder: (context, state) => const AdminGivingOverviewScreen(),
        routes: [
          // Listed before ':fundId' so '/giving/funds/new' matches this
          // literal route rather than being captured as a fund id.
          GoRoute(
            path: 'funds/new',
            builder: (context, state) => const FundAdminFormScreen(),
          ),
          GoRoute(
            path: 'funds/:fundId',
            builder: (context, state) => FundAdminFormScreen(
              existingFund: state.extra as Fund?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.sermons,
        builder: (context, state) => const SermonsAdminScreen(),
        routes: [
          // Listed before ':sermonId' so '/sermons/new' matches this
          // literal route rather than being captured as a sermon id.
          GoRoute(
            path: 'new',
            builder: (context, state) => const SermonAdminFormScreen(),
          ),
          GoRoute(
            path: ':sermonId',
            builder: (context, state) => SermonAdminFormScreen(
              existingSermon: state.extra as Sermon?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.events,
        builder: (context, state) => const EventsAdminScreen(),
        routes: [
          // Listed before ':eventId' so '/events/new' matches this
          // literal route rather than being captured as an event id.
          GoRoute(
            path: 'new',
            builder: (context, state) => const EventAdminFormScreen(),
          ),
          GoRoute(
            path: ':eventId',
            builder: (context, state) => EventAdminFormScreen(
              existingEvent: state.extra as Event?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.announcements,
        builder: (context, state) => const AnnouncementsAdminScreen(),
        routes: [
          // Listed before ':announcementId' so '/announcements/new'
          // matches this literal route rather than being captured as an
          // announcement id.
          GoRoute(
            path: 'new',
            builder: (context, state) => const AnnouncementAdminFormScreen(),
          ),
          GoRoute(
            path: ':announcementId',
            builder: (context, state) => AnnouncementAdminFormScreen(
              existingAnnouncement: state.extra as Announcement?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.prophetic,
        builder: (context, state) => const PropheticContentAdminScreen(),
        routes: [
          GoRoute(
            path: 'daily/new',
            builder: (context, state) => const DailyContentAdminFormScreen(),
          ),
          GoRoute(
            path: 'daily/:contentId',
            builder: (context, state) => DailyContentAdminFormScreen(
              existingContent: state.extra as DailyContent?,
            ),
          ),
          GoRoute(
            path: 'focus/new',
            builder: (context, state) => const PrayerFocusAdminFormScreen(),
          ),
          GoRoute(
            path: 'focus/:focusId',
            builder: (context, state) => PrayerFocusAdminFormScreen(
              existingFocus: state.extra as PrayerFocus?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.liveStream,
        builder: (context, state) => const LiveStreamServiceTimesAdminScreen(),
        routes: [
          GoRoute(
            path: 'service-times/new',
            builder: (context, state) => const ServiceTimeAdminFormScreen(),
          ),
          GoRoute(
            path: 'service-times/:serviceTimeId',
            builder: (context, state) => ServiceTimeAdminFormScreen(
              existingServiceTime: state.extra as ServiceTime?,
            ),
          ),
          // Listed before ':programId' so 'programs/new' matches this
          // literal route rather than being captured as a program id.
          GoRoute(
            path: 'programs/new',
            builder: (context, state) => const LiveTvProgramAdminFormScreen(),
          ),
          GoRoute(
            path: 'programs/:programId',
            builder: (context, state) => LiveTvProgramAdminFormScreen(
              existingProgram: state.extra as LiveTvProgram?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.ministries,
        builder: (context, state) => const MinistriesAdminScreen(),
        routes: [
          // Listed before ':ministryId' so '/ministries/new' matches
          // this literal route rather than being captured as a
          // ministry id.
          GoRoute(
            path: 'new',
            builder: (context, state) => const MinistryAdminFormScreen(),
          ),
          GoRoute(
            path: ':ministryId',
            builder: (context, state) => MinistryAdminFormScreen(
              existingMinistry: state.extra as Ministry?,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.bibleStudy,
        builder: (context, state) => const BibleStudyCoursesAdminScreen(),
        routes: [
          // Listed before ':courseId' so '/bible-study/new' matches this
          // literal route rather than being captured as a course id.
          GoRoute(
            path: 'new',
            builder: (context, state) => const BibleStudyCourseAdminFormScreen(),
          ),
          GoRoute(
            path: ':courseId',
            builder: (context, state) => BibleStudyCourseAdminFormScreen(
              existingCourse: state.extra as BibleStudyCourse?,
            ),
            routes: [
              GoRoute(
                path: 'lessons',
                builder: (context, state) => BibleStudyLessonsAdminScreen(
                  course: state.extra! as BibleStudyCourse,
                ),
                routes: [
                  // Listed before ':lessonId' so '.../lessons/new' matches
                  // this literal route rather than being captured as a
                  // lesson id.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => BibleStudyLessonAdminFormScreen(
                      courseId: state.pathParameters['courseId']!,
                    ),
                  ),
                  GoRoute(
                    path: ':lessonId',
                    builder: (context, state) => BibleStudyLessonAdminFormScreen(
                      courseId: state.pathParameters['courseId']!,
                      existingLesson: state.extra as BibleStudyLesson?,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AdminRoutes.reports,
        builder: (context, state) => const ReportsAdminScreen(),
      ),
      GoRoute(
        path: AdminRoutes.videoCalls,
        builder: (context, state) => const VideoCallsAdminScreen(),
      ),
      // 'groups/new' listed before 'groups/:groupCallId' so it matches
      // this literal route rather than being captured as a group call id;
      // 'groups/:groupCallId/edit' is unambiguous regardless of order
      // since it's a different segment count.
      GoRoute(
        path: AdminRoutes.videoCallGroupNew,
        builder: (context, state) => GroupCallAdminFormScreen(
          prefill: state.extra as GroupCallPrefill?,
        ),
      ),
      GoRoute(
        path: '/video-calls/groups/:groupCallId/edit',
        builder: (context, state) => GroupCallAdminFormScreen(
          existingGroupCall: state.extra as GroupCall?,
        ),
      ),
      GoRoute(
        path: '/video-calls/groups/:groupCallId',
        builder: (context, state) => GroupCallAdminDetailScreen(
          groupCallId: state.pathParameters['groupCallId']!,
        ),
      ),
      GoRoute(
        path: AdminRoutes.videoCallInProgress,
        builder: (context, state) => InCallScreen(args: state.extra! as InCallArgs),
      ),
      GoRoute(
        path: '/catalog/:tableKey',
        builder: (context, state) {
          final spec = _specForKey(state.pathParameters['tableKey']!)!;
          return AdminCatalogListScreen(spec: spec);
        },
        routes: [
          // Listed before ':rowId' so '/catalog/:tableKey/new' matches
          // this literal route rather than being captured as a row id.
          GoRoute(
            path: 'new',
            builder: (context, state) {
              final spec = _specForKey(state.pathParameters['tableKey']!)!;
              return AdminCatalogFormScreen(spec: spec);
            },
          ),
          GoRoute(
            path: ':rowId',
            builder: (context, state) {
              final spec = _specForKey(state.pathParameters['tableKey']!)!;
              return AdminCatalogFormScreen(
                spec: spec,
                existingRow: state.extra as Map<String, dynamic>?,
              );
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          'Page not found: ${state.uri.path}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ),
  );
}
