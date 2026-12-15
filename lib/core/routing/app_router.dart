import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/bible_study/domain/entities/bible_books.dart';
import '../../features/bible_study/domain/entities/bible_study_course.dart';
import '../../features/bible_study/presentation/screens/bible_books_screen.dart';
import '../../features/bible_study/presentation/screens/bible_chapter_screen.dart';
import '../../features/bible_study/presentation/screens/bible_chapters_screen.dart';
import '../../features/bible_study/presentation/screens/bible_study_courses_screen.dart';
import '../../features/bible_study/presentation/screens/course_lessons_screen.dart';
import '../../features/bible_study/presentation/screens/devotional_screen.dart';
import '../../features/bible_study/presentation/screens/lesson_step_args.dart';
import '../../features/bible_study/presentation/screens/offline_bibles_screen.dart';
import '../../features/bible_study/presentation/screens/scripture_screen.dart';
import '../../features/church_hub/presentation/screens/home_dashboard_screen.dart';
import '../../features/giving/presentation/screens/giving_history_screen.dart';
import '../../features/giving/presentation/screens/giving_review_screen.dart';
import '../../features/giving/presentation/screens/giving_screen.dart';
import '../../features/live_church/presentation/screens/my_sermons_screen.dart';
import '../../features/live_church/presentation/screens/sermon_detail_screen.dart';
import '../../features/live_church/presentation/screens/sermons_screen.dart';
import '../../features/live_church/presentation/screens/watch_live_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/radio/presentation/screens/radio_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/events/presentation/screens/events_screen.dart';
import '../../features/prayer/presentation/screens/prayer_screen.dart';
import '../../features/testimonies/presentation/screens/testimonies_screen.dart';
import '../../features/testimonies/presentation/screens/testimony_detail_screen.dart';
import '../../features/prophetic_seed/presentation/screens/prophetic_seed_screen.dart';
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
final GlobalKey<NavigatorState> _messagesNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'messages');
final GlobalKey<NavigatorState> _bibleNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'bible',
);
final GlobalKey<NavigatorState> _plansNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'plans',
);
final GlobalKey<NavigatorState> _giveNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'give',
);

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

      // No login wall: the app is browsable while signed out. Login/
      // Register/Forgot-password are reachable on demand (from Profile,
      // or from a feature that needs an account, like Giving) rather
      // than forced at launch. The only redirect left is the inverse —
      // bounce an already-authenticated session off those auth routes.
      switch (status) {
        case AuthStatusUnknown():
        case AuthStatusUnauthenticated():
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
            AppShellScaffold(navigationShell: navigationShell, location: state.uri.path),
        branches: [
          // Home — the dashboard, Live Service (pushed), and account
          // access (Profile, pushed from the header, not its own tab).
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
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: AppRoutes.propheticSeed,
                builder: (context, state) => const PropheticSeedScreen(),
              ),
              GoRoute(
                path: AppRoutes.prayer,
                builder: (context, state) => PrayerScreen(
                  initialTab: state.uri.queryParameters['tab'] == 'mine' ? PrayerTab.mine : PrayerTab.wall,
                ),
              ),
              GoRoute(
                path: AppRoutes.events,
                builder: (context, state) => EventsScreen(onlyMine: state.uri.queryParameters['mine'] == '1'),
              ),
              GoRoute(
                path: '${AppRoutes.events}/:id',
                builder: (context, state) => EventDetailScreen(eventId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: AppRoutes.testimonies,
                builder: (context, state) => const TestimoniesScreen(),
              ),
              GoRoute(
                path: '${AppRoutes.testimonies}/:id',
                builder: (context, state) => TestimonyDetailScreen(testimonyId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: AppRoutes.radio,
                builder: (context, state) => const RadioScreen(),
              ),
            ],
          ),
          // Messages (sermon/message library).
          StatefulShellBranch(
            navigatorKey: _messagesNavigatorKey,
            routes: [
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
            ],
          ),
          // Bible (standalone reader) + Offline Bibles (pushed).
          StatefulShellBranch(
            navigatorKey: _bibleNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.bible,
                builder: (context, state) => const BibleBooksScreen(),
                routes: [
                  // Listed before ':book' so '/bible/offline' matches this
                  // literal route rather than being captured as a book.
                  GoRoute(
                    path: 'offline',
                    builder: (context, state) => const OfflineBiblesScreen(),
                  ),
                  GoRoute(
                    path: ':book',
                    builder: (context, state) {
                      final String book = Uri.decodeComponent(
                        state.pathParameters['book']!,
                      );
                      final int chapterCount = bibleBooks.firstWhere((b) => b.$1 == book).$2;
                      return BibleChaptersScreen(
                        book: book,
                        chapterCount: chapterCount,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: ':chapter',
                        builder: (context, state) => BibleChapterScreen(
                          book: Uri.decodeComponent(
                            state.pathParameters['book']!,
                          ),
                          chapter: int.parse(
                            state.pathParameters['chapter']!,
                          ),
                          // Audio reading carried on from the chapter before.
                          autoplay: state.extra == true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Plans (Bible Study courses/lessons) + Devotion (pushed).
          StatefulShellBranch(
            navigatorKey: _plansNavigatorKey,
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
          // Give (Giving).
          StatefulShellBranch(
            navigatorKey: _giveNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.giving,
                builder: (context, state) => const GivingScreen(),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => const GivingHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'review',
                    builder: (context, state) => const GivingReviewScreen(),
                  ),
                ],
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
