import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_users_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/users_admin_screen.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';

import '../../fakes/fake_admin_users_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({required FakeAdminUsersRepository repository, String signedInAs = 'someone-else'}) {
    return ProviderScope(
      overrides: [
        adminUsersRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue(signedInAs),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const UsersAdminScreen()),
    );
  }

  testWidgets('renders every member with name, email, and role', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(repository: FakeAdminUsersRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('jane@example.com'), findsOneWidget);
    expect(find.text('Site Admin'), findsOneWidget);
    expect(find.text('Member'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });

  testWidgets(
    'changing a role opens a confirm dialog; confirming updates it',
    (tester) async {
      final repository = FakeAdminUsersRepository();
      await tester.pumpWidget(wrap(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Member'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Admin').last);
      await tester.pumpAndSettle();

      expect(find.text('Grant admin access?'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(repository.lastUpdateArgs?.userId, testAdminUser.id);
      expect(repository.lastUpdateArgs?.role, UserRole.admin);
    },
  );

  testWidgets(
    'a failed role change shows the error instead of failing silently',
    (tester) async {
      final repository = FakeAdminUsersRepository();
      await tester.pumpWidget(wrap(repository: repository));
      await tester.pumpAndSettle();

      // The list already loaded successfully; only the upcoming update
      // call should fail — matches an RLS rejection on a write that
      // otherwise looks like nothing happened.
      repository.failureToReturn = const Failure.server(
        message: 'new row violates row-level security policy',
      );

      await tester.tap(find.text('Member'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Admin').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(
        find.text('new row violates row-level security policy'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    "the signed-in admin can't change their own role",
    (tester) async {
      await tester.pumpWidget(
        wrap(
          repository: FakeAdminUsersRepository(),
          signedInAs: testAdminUser2.id,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byTooltip("You can't change your own role."),
        findsOneWidget,
      );
    },
  );

  testWidgets('shows an empty state when there are no members', (
    tester,
  ) async {
    final repository = FakeAdminUsersRepository()..usersToReturn = [];
    await tester.pumpWidget(wrap(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('No members yet.'), findsOneWidget);
  });
}
