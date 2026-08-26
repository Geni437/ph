import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/bible_study/domain/entities/bible_study_course.dart';
import '../../features/bible_study/presentation/screens/bible_study_courses_screen.dart';
import '../../features/bible_study/presentation/screens/course_lessons_screen.dart';
import '../../features/bible_study/presentation/screens/devotional_screen.dart';
import '../../features/bible_study/presentation/screens/lesson_step_args.dart';
import '../../features/bible_study/presentation/screens/scripture_screen.dart';
import '../../features/church_hub/presentation/screens/home_dashboard_screen.dart';
import '../../features/church_hub/presentation/screens/prophetic_word_screen.dart';
import '../../features/community_feed/presentation/screens/community_feed_screen.dart';
import '../../features/community_feed/presentation/screens/new_post_screen.dart';
import '../../features/community_feed/presentation/screens/post_detail_screen.dart';
import '../../features/dream_journal/domain/entities/dream_entry.dart';
import '../../features/dream_journal/presentation/screens/dream_entry_form_screen.dart';
import '../../features/dream_journal/presentation/screens/dream_journal_screen.dart';
import '../../features/dream_journal/presentation/screens/dream_review_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/events/presentation/screens/events_screen.dart';
import '../../features/events/presentation/screens/my_events_screen.dart';
import '../../features/giving/domain/entities/fund.dart';
import '../../features/giving/domain/entities/paypal_checkout.dart';
import '../../features/giving/presentation/screens/fund_detail_screen.dart';
import '../../features/giving/presentation/screens/giving_history_screen.dart';
import '../../features/giving/presentation/screens/giving_review_screen.dart';
import '../../features/giving/presentation/screens/giving_screen.dart';
import '../../features/giving/presentation/screens/paypal_checkout_screen.dart';
import '../../features/growth_tracker/presentation/screens/growth_tracker_screen.dart';
import '../../features/live_calls/presentation/screens/call_request_detail_screen.dart';
import '../../features/live_calls/presentation/screens/group_call_detail_screen.dart';
import '../../features/live_calls/presentation/screens/in_call_args.dart';
import '../../features/live_calls/presentation/screens/in_call_screen.dart';
import '../../features/live_calls/presentation/screens/live_calls_home_screen.dart';
import '../../features/live_calls/presentation/screens/my_calls_screen.dart';
import '../../features/live_calls/presentation/screens/request_call_screen.dart';
import '../../features/live_church/presentation/screens/my_sermons_screen.dart';
import '../../features/live_church/presentation/screens/sermon_detail_screen.dart';
import '../../features/live_church/presentation/screens/sermons_screen.dart';
import '../../features/live_church/presentation/screens/watch_live_screen.dart';
import '../../features/ministries/presentation/screens/ministries_screen.dart';
import '../../features/ministries/presentation/screens/ministry_detail_screen.dart';
import '../../features/ministries/presentation/screens/ministry_members_screen.dart';
import '../../features/ministries/presentation/screens/my_ministries_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/prayer_requests/presentation/screens/my_prayer_requests_screen.dart';
import '../../features/prayer_requests/presentation/screens/prayer_requests_review_screen.dart';
import '../../features/prayer_requests/presentation/screens/submit_prayer_request_screen.dart';
import '../../features/prayer_wall/presentation/screens/prayer_wall_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/testimony_tracker/domain/entities/testimony.dart';
import '../../features/testimony_tracker/presentation/screens/my_testimonies_screen.dart';
import '../../features/testimony_tracker/presentation/screens/public_testimonies_screen.dart';
import '../../features/testimony_tracker/presentation/screens/testimony_form_screen.dart';
import '../../features/testimony_tracker/presentation/screens/testimony_review_screen.dart';
import '../widgets/app_shell_scaffold.dart';
import 'app_routes.dart';
import 'go_router_refresh_stream.dart';

part 'app_router.g.dart';

const Set<String> _authRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'home',
);
final GlobalKey<NavigatorState> _studyNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'study',
);
final GlobalKey<NavigatorState> _eventsNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'events',
);
final GlobalKey<NavigatorState> _communityNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'community');
final GlobalKey<NavigatorState> _giveNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'give',
);
final GlobalKey<NavigatorState> _profileNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'profile');

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshStream = GoRouterRefreshStream<AuthStatus>(
    ref.watch(authRepositoryProvider).authStateChanges,
    initialValue: const AuthStatus.unknown(),
  );
  ref.onDispose(refreshStream.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refreshStream,
    redirect: (context, state) {
      final AuthStatus status = refreshStream.value;
      final bool onAuthRoute = _authRoutes.contains(state.matchedLocation);
      final bool onResetRoute =
          state.matchedLocation == AppRoutes.resetPassword;

      switch (status) {
        case AuthStatusUnknown():
          return null;
        case AuthStatusUnauthenticated():
          if (!onAuthRoute && !onResetRoute) return AppRoutes.login;
          return null;
        case AuthStatusAuthenticated():
          if (onAuthRoute) return AppRoutes.home;
          return null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShellScaffold(navigationShell: navigationShell),
        branches: [
          // Home — the dashboard, plus every section reached from its
          // quick-access grid or the "My X" profile rows (Sermons, Watch
          // Live, Prayer Wall, Prayer Requests, Dream Journal, Testimonies,
          // Growth Tracker, Ministries). None of these have their own
          // bottom-nav tab in the 2026-08-17 redesign — only Home, Study,
          // Events, Give, and Profile do.
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeDashboardScreen(),
              ),
              GoRoute(
                path: AppRoutes.live,
                builder: (context, state) => const WatchLiveScreen(),
              ),
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => const NotificationsScreen(),
              ),
              GoRoute(
                path: AppRoutes.propheticWord,
                builder: (context, state) => const PropheticWordScreen(),
              ),
              GoRoute(
                path: AppRoutes.liveCalls,
                builder: (context, state) => const LiveCallsHomeScreen(),
                routes: [
                  // Listed before 'requests/:requestId' so 'new'/'my'/'call'
                  // match these literal routes rather than being captured.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const RequestCallScreen(),
                  ),
                  GoRoute(
                    path: 'my',
                    builder: (context, state) => const MyCallsScreen(),
                  ),
                  GoRoute(
                    path: 'call',
                    builder: (context, state) =>
                        InCallScreen(args: state.extra! as InCallArgs),
                  ),
                  GoRoute(
                    path: 'requests/:requestId',
                    builder: (context, state) => CallRequestDetailScreen(
                      requestId: state.pathParameters['requestId']!,
                    ),
                  ),
                  GoRoute(
                    path: 'groups/:groupCallId',
                    builder: (context, state) => GroupCallDetailScreen(
                      groupCallId: state.pathParameters['groupCallId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.sermons,
                builder: (context, state) => const SermonsScreen(),
                routes: [
                  // Listed before ':sermonId' so '/sermons/my' matches
                  // this literal route rather than being captured as a
                  // sermon id.
                  GoRoute(
                    path: 'my',
                    builder: (context, state) => const MySermonsScreen(),
                  ),
                  GoRoute(
                    path: ':sermonId',
                    builder: (context, state) => SermonDetailScreen(
                      sermonId: state.pathParameters['sermonId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.ministries,
                builder: (context, state) => const MinistriesScreen(),
                routes: [
                  // Listed before ':ministryId' so '/ministries/my'
                  // matches this literal route rather than being
                  // captured as a ministry id.
                  GoRoute(
                    path: 'my',
                    builder: (context, state) => const MyMinistriesScreen(),
                  ),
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
                path: AppRoutes.prayerRequests,
                builder: (context, state) => const SubmitPrayerRequestScreen(),
                routes: [
                  GoRoute(
                    path: 'my',
                    builder: (context, state) => const MyPrayerRequestsScreen(),
                  ),
                  GoRoute(
                    path: 'review',
                    builder: (context, state) =>
                        const PrayerRequestsReviewScreen(),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.prayerWall,
                builder: (context, state) => const PrayerWallScreen(),
              ),
              GoRoute(
                path: AppRoutes.growthTracker,
                builder: (context, state) => const GrowthTrackerScreen(),
              ),
              GoRoute(
                path: AppRoutes.dreamJournal,
                builder: (context, state) => const DreamJournalScreen(),
                routes: [
                  // Listed before ':entryId' so '/dream-journal/new'
                  // and '/dream-journal/review' match these literal
                  // routes rather than being captured as an entry id.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const DreamEntryFormScreen(),
                  ),
                  GoRoute(
                    path: 'review',
                    builder: (context, state) => const DreamReviewScreen(),
                  ),
                  GoRoute(
                    path: ':entryId',
                    builder: (context, state) => DreamEntryFormScreen(
                      existingEntry: state.extra as DreamEntry?,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.testimonies,
                builder: (context, state) => const PublicTestimoniesScreen(),
                routes: [
                  // Listed before ':testimonyId' so '/testimonies/my',
                  // '/testimonies/new' and '/testimonies/review' match
                  // these literal routes rather than being captured as
                  // a testimony id.
                  GoRoute(
                    path: 'my',
                    builder: (context, state) => const MyTestimoniesScreen(),
                  ),
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const TestimonyFormScreen(),
                  ),
                  GoRoute(
                    path: 'review',
                    builder: (context, state) => const TestimonyReviewScreen(),
                  ),
                  GoRoute(
                    path: ':testimonyId',
                    builder: (context, state) => TestimonyFormScreen(
                      existingTestimony: state.extra as Testimony?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Study (Bible Study).
          StatefulShellBranch(
            navigatorKey: _studyNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.bibleStudy,
                builder: (context, state) => const BibleStudyCoursesScreen(),
                routes: [
                  GoRoute(
                    path: ':courseId',
                    builder: (context, state) => CourseLessonsScreen(
                      course: state.extra! as BibleStudyCourse,
                    ),
                    routes: [
                      GoRoute(
                        path: ':lessonId',
                        builder: (context, state) => DevotionalScreen(
                          args: state.extra! as LessonStepArgs,
                        ),
                        routes: [
                          GoRoute(
                            path: 'scripture',
                            builder: (context, state) => ScriptureScreen(
                              args: state.extra! as LessonStepArgs,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Events.
          StatefulShellBranch(
            navigatorKey: _eventsNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.events,
                builder: (context, state) => const EventsScreen(),
                routes: [
                  // Listed before ':eventId' so '/events/my' matches
                  // this literal route rather than being captured as an
                  // event id.
                  GoRoute(
                    path: 'my',
                    builder: (context, state) => const MyEventsScreen(),
                  ),
                  GoRoute(
                    path: ':eventId',
                    builder: (context, state) => EventDetailScreen(
                      eventId: state.pathParameters['eventId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Community (Community Feed).
          StatefulShellBranch(
            navigatorKey: _communityNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.communityFeed,
                builder: (context, state) => const CommunityFeedScreen(),
                routes: [
                  // Listed before ':postId' so '/community/new' matches
                  // this literal route rather than being captured as a
                  // post id.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const NewPostScreen(),
                  ),
                  GoRoute(
                    path: ':postId',
                    builder: (context, state) => PostDetailScreen(
                      postId: state.pathParameters['postId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Give (Giving).
          StatefulShellBranch(
            navigatorKey: _giveNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.giving,
                builder: (context, state) => const GivingScreen(),
                routes: [
                  // Listed before ':fundId' so '/giving/history',
                  // '/giving/review', and '/giving/checkout' match these
                  // literal routes rather than being captured as a fund id.
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => const GivingHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'review',
                    builder: (context, state) => const GivingReviewScreen(),
                  ),
                  GoRoute(
                    path: 'checkout',
                    builder: (context, state) => PaypalCheckoutScreen(
                      checkout: state.extra! as PaypalCheckout,
                    ),
                  ),
                  GoRoute(
                    path: ':fundId',
                    builder: (context, state) =>
                        FundDetailScreen(fund: state.extra! as Fund),
                  ),
                ],
              ),
            ],
          ),
          // Profile.
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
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
