import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/home_dashboard_screen.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/fakes/fake_auth_repository.dart';
import '../../fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(FakeAuthRepository authRepository) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(),
        ),
        currentProfileProvider.overrideWith(
          (ref) async => const Profile(
            id: 'u1',
            displayName: 'Ann',
            role: UserRole.member,
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HomeDashboardScreen(),
      ),
    );
  }

  testWidgets('shows a loading state before auth status resolves', (
    tester,
  ) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Good morning'), findsNothing);
  });

  testWidgets('renders the dashboard once authenticated', (tester) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    expect(find.text(testAnnouncement.title), findsOneWidget);
    expect(find.textContaining('Good'), findsOneWidget);
    expect(find.textContaining(', Ann'), findsOneWidget);
  });

  testWidgets('pull-to-refresh does not throw', (tester) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
