import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';
import 'package:kingdom_platform/features/profile/presentation/screens/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/fakes/fake_auth_repository.dart';

class _SignOutSpyAuthRepository extends FakeAuthRepository {
  bool signOutCalled = false;

  @override
  Future<Result<void>> signOut() async {
    signOutCalled = true;
    return super.signOut();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap({required FakeAuthRepository authRepository}) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        currentProfileProvider.overrideWith(
          (ref) async => const Profile(
            id: 'u1',
            displayName: 'Ann Member',
            role: UserRole.member,
          ),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const ProfileScreen()),
    );
  }

  testWidgets('renders the display name and role', (tester) async {
    await tester.pumpWidget(wrap(authRepository: FakeAuthRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Ann Member'), findsOneWidget);
    expect(find.text('Member'), findsOneWidget);
  });

  testWidgets('confirming the sign-out sheet calls the repository', (
    tester,
  ) async {
    final spy = _SignOutSpyAuthRepository();
    addTearDown(spy.dispose);

    await tester.pumpWidget(wrap(authRepository: spy));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Sign Out'), 200);
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    expect(find.text('Are you sure you want to sign out?'), findsOneWidget);

    await tester.tap(find.text('Sign Out').last);
    await tester.pumpAndSettle();

    expect(spy.signOutCalled, isTrue);
  });

  testWidgets('cancelling the sign-out sheet does not sign out', (
    tester,
  ) async {
    final spy = _SignOutSpyAuthRepository();
    addTearDown(spy.dispose);

    await tester.pumpWidget(wrap(authRepository: spy));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Sign Out'), 200);
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(spy.signOutCalled, isFalse);
  });
}
