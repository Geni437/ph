import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/routing/admin_router.dart';
import 'package:kingdom_platform/core/routing/admin_routes.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

import '../../features/auth/fakes/fake_auth_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'a non-admin deep-linking to an admin route is redirected to home, '
    'not shown the admin screen',
    (tester) async {
      final fakeAuthRepository = FakeAuthRepository();
      addTearDown(fakeAuthRepository.dispose);
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuthRepository),
          currentProfileProvider.overrideWith(
            (ref) async => const Profile(
              id: 'u1',
              displayName: 'Ann',
              role: UserRole.member,
            ),
          ),
        ],
      );

      final GoRouter router = container.read(adminRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      fakeAuthRepository.emitAuthStatus(
        const AuthStatus.authenticated(testUser),
      );
      await tester.pumpAndSettle();

      router.go(AdminRoutes.users);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AdminRoutes.home);
      expect(find.text('Admin access only'), findsOneWidget);

      container.dispose();
      await tester.pump();
    },
  );

  testWidgets(
    'an admin deep-linking to an admin route reaches it, not redirected',
    (tester) async {
      final fakeAuthRepository = FakeAuthRepository();
      addTearDown(fakeAuthRepository.dispose);
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuthRepository),
          currentProfileProvider.overrideWith(
            (ref) async => const Profile(
              id: 'u1',
              displayName: 'Ann',
              role: UserRole.admin,
            ),
          ),
        ],
      );

      final GoRouter router = container.read(adminRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      fakeAuthRepository.emitAuthStatus(
        const AuthStatus.authenticated(testUser),
      );
      await tester.pumpAndSettle();

      router.go(AdminRoutes.settings);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AdminRoutes.settings);
      expect(find.text('Admin access only'), findsNothing);

      container.dispose();
      await tester.pump();
    },
  );
}
