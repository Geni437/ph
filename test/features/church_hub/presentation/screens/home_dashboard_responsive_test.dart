import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/home_dashboard_screen.dart';
import 'package:kingdom_platform/features/church_hub/presentation/widgets/daily_content_cards.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/fakes/fake_auth_repository.dart';
import '../../fakes/fake_church_hub_repository.dart';

/// Verifies `HomeDashboardScreen` actually switches layout at the tablet
/// breakpoint — the daily-content cards sit side-by-side in a `Row` on a
/// wide viewport, and stacked with no `Row` ancestor on a narrow one.
void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpDashboard(WidgetTester tester) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuthRepository),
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
      ),
    );
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();
  }

  testWidgets('stacks single-column on a phone-width viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpDashboard(tester);

    final rowAncestor = find.ancestor(
      of: find.byType(DailyDeclarationCard),
      matching: find.byType(Row),
    );
    expect(rowAncestor, findsNothing);
  });

  testWidgets('places daily-content cards side by side on a tablet-width viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpDashboard(tester);

    final rowAncestor = find.ancestor(
      of: find.byType(DailyDeclarationCard),
      matching: find.byType(Row),
    );
    expect(rowAncestor, findsWidgets);
  });
}
