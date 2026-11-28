import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/routing/app_router.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/auth/presentation/screens/login_screen.dart';
import 'package:kingdom_platform/features/bible_study/presentation/screens/bible_study_courses_screen.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/home_dashboard_screen.dart';
import 'package:kingdom_platform/features/live_church/presentation/screens/sermons_screen.dart';
import 'package:kingdom_platform/features/profile/presentation/screens/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/fakes/fake_auth_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('unauthenticated status redirects away from home to /login', (
    tester,
  ) async {
    final fakeRepository = FakeAuthRepository();
    addTearDown(fakeRepository.dispose);
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
    );
    addTearDown(container.dispose);

    final GoRouter router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    // Before any auth-state emission, status is `unknown` — no redirect
    // yet, so the home route's widget is showing (its own loading state).
    expect(find.byType(HomeDashboardScreen), findsOneWidget);

    fakeRepository.emitAuthStatus(const AuthStatus.unauthenticated());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeDashboardScreen), findsNothing);
  });

  testWidgets('authenticated status on an auth route redirects home', (
    tester,
  ) async {
    final fakeRepository = FakeAuthRepository();
    addTearDown(fakeRepository.dispose);
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
    );

    final GoRouter router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    fakeRepository.emitAuthStatus(const AuthStatus.unauthenticated());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    fakeRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    expect(find.byType(HomeDashboardScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    // Dispose (rather than relying on addTearDown) and pump within the
    // test body itself, so the zero-duration Timer Riverpod's scheduler
    // uses to dispose autodispose providers has a chance to fire before
    // flutter_test's end-of-test pending-timer invariant check runs.
    container.dispose();
    await tester.pump();
  });

  testWidgets(
    'tapping a bottom-nav destination switches branches and keeps each '
    "branch's own back stack",
    (tester) async {
      final fakeRepository = FakeAuthRepository();
      addTearDown(fakeRepository.dispose);
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );

      final GoRouter router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      fakeRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
      await tester.pumpAndSettle();

      expect(find.byType(HomeDashboardScreen), findsOneWidget);
      expect(find.text('Plans'), findsWidgets); // bottom-nav label
      expect(find.text('Messages'), findsWidgets);

      await tester.tap(find.text('Plans').last);
      await tester.pumpAndSettle();
      expect(find.byType(BibleStudyCoursesScreen), findsOneWidget);
      expect(find.byType(HomeDashboardScreen), findsNothing);

      await tester.tap(find.text('Messages').last);
      await tester.pumpAndSettle();
      expect(find.byType(SermonsScreen), findsOneWidget);
      expect(find.byType(BibleStudyCoursesScreen), findsNothing);

      // Switching back to Home returns to its own root, not a stale
      // stack from another branch.
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      expect(find.byType(HomeDashboardScreen), findsOneWidget);

      // Profile is reached via the Home header's account icon (pushed on
      // Home's own branch stack), not its own tab.
      await tester.tap(find.byTooltip('Account'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);

      container.dispose();
      await tester.pump();
    },
  );
}
