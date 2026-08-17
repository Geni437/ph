import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_overview_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/admin_home_screen.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';

import '../../../auth/fakes/fake_auth_repository.dart';
import '../../../church_hub/fakes/fake_church_hub_repository.dart';
import '../../../dream_journal/fakes/fake_dream_journal_repository.dart';
import '../../../events/fakes/fake_events_repository.dart';
import '../../../giving/fakes/fake_giving_repository.dart';
import '../../../live_church/fakes/fake_live_church_repository.dart';
import '../../../ministries/fakes/fake_ministries_repository.dart';
import '../../../prayer_requests/fakes/fake_prayer_requests_repository.dart';
import '../../../prayer_wall/fakes/fake_prayer_wall_repository.dart';
import '../../../testimony_tracker/fakes/fake_testimony_tracker_repository.dart';
import '../../fakes/fake_admin_overview_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(FakeAuthRepository authRepository, {required UserRole role}) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        currentProfileProvider.overrideWith(
          (ref) async => Profile(id: 'u1', displayName: 'Ann', role: role),
        ),
        adminOverviewRepositoryProvider.overrideWithValue(
          FakeAdminOverviewRepository(),
        ),
        ministriesRepositoryProvider.overrideWithValue(
          FakeMinistriesRepository(),
        ),
        givingRepositoryProvider.overrideWithValue(FakeGivingRepository()),
        eventsRepositoryProvider.overrideWithValue(FakeEventsRepository()),
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(),
        ),
        prayerRequestsRepositoryProvider.overrideWithValue(
          FakePrayerRequestsRepository(),
        ),
        prayerWallRepositoryProvider.overrideWithValue(
          FakePrayerWallRepository(),
        ),
        dreamJournalRepositoryProvider.overrideWithValue(
          FakeDreamJournalRepository(),
        ),
        testimonyTrackerRepositoryProvider.overrideWithValue(
          FakeTestimonyTrackerRepository(),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const AdminHomeScreen()),
    );
  }

  testWidgets('shows a loading state before auth status resolves', (
    tester,
  ) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository, role: UserRole.admin));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the Overview dashboard for an admin profile', (
    tester,
  ) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository, role: UserRole.admin));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Total Members'), findsOneWidget);
    expect(find.text('Pending Approvals'), findsOneWidget);
    // Below the fold in a ListView with the stat grid and approval
    // queue above it — scroll it into view first, the same recipe
    // established since Phase 10 for widgets past the test viewport.
    // The Drawer's own (closed but still-mounted) ListView is also a
    // Scrollable, so the body list is targeted explicitly by key.
    final bodyScrollable = find.descendant(
      of: find.byKey(const Key('adminOverviewBody')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('At a Glance'),
      500,
      scrollable: bodyScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('At a Glance'), findsOneWidget);
    expect(find.text('Admin access only'), findsNothing);
  });

  testWidgets('opens the Drawer with every content section', (tester) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository, role: UserRole.admin));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Sermons & Podcasts'), findsOneWidget);
    // Below the fold in the Drawer's own scrollable list — the closed
    // body ListView is also still mounted (just off-screen) behind the
    // open Drawer, so it's targeted explicitly by key.
    final drawerScrollable = find.descendant(
      of: find.byKey(const Key('adminDrawerList')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Bible Study'),
      500,
      scrollable: drawerScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Bible Study'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Settings'),
      500,
      scrollable: drawerScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Approvals'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('shows the access-denied view for a non-admin profile', (
    tester,
  ) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository, role: UserRole.member));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    expect(find.text('Admin access only'), findsOneWidget);
    expect(find.text('Overview'), findsNothing);
  });

  testWidgets('tapping Sign Out on the access-denied view signs out', (
    tester,
  ) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository, role: UserRole.member));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
