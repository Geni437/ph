import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/admin_console/domain/catalog_table_spec.dart';
import '../../features/admin_console/presentation/screens/admin_catalog_form_screen.dart';
import '../../features/admin_console/presentation/screens/admin_catalog_list_screen.dart';
import '../../features/admin_console/presentation/screens/admin_giving_overview_screen.dart';
import '../../features/admin_console/presentation/screens/admin_home_screen.dart';
import '../../features/admin_console/presentation/screens/admin_settings_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_course_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_courses_admin_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_lesson_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/bible_study_lessons_admin_screen.dart';
import '../../features/admin_console/presentation/screens/fund_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/live_stream_service_times_admin_screen.dart';
import '../../features/admin_console/presentation/screens/prophetic_seed_admin_screen.dart';
import '../../features/admin_console/presentation/screens/reports_admin_screen.dart';
import '../../features/admin_console/presentation/screens/sermon_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/sermons_admin_screen.dart';
import '../../features/admin_console/presentation/screens/service_time_admin_form_screen.dart';
import '../../features/admin_console/presentation/screens/users_admin_screen.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/bible_study/domain/entities/bible_study_course.dart';
import '../../features/bible_study/domain/entities/bible_study_lesson.dart';
import '../../features/church_hub/domain/entities/service_time.dart';
import '../../features/giving/domain/entities/fund.dart';
import '../../features/live_church/domain/entities/sermon.dart';
import '../../features/profile/domain/entities/profile.dart';
import '../../features/profile/presentation/providers/current_profile_provider.dart';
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
        path: AdminRoutes.users,
        builder: (context, state) => const UsersAdminScreen(),
      ),
      GoRoute(
        path: AdminRoutes.settings,
        builder: (context, state) => const AdminSettingsScreen(),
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
        path: AdminRoutes.propheticSeed,
        builder: (context, state) => const PropheticSeedAdminScreen(),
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
