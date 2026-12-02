import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/users/users_desktop_screen.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_users_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/domain/repositories/admin_users_repository.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';

import '../../features/admin_console/fakes/fake_admin_users_repository.dart';

void main() {
  Future<FakeAdminUsersRepository> pump(WidgetTester tester, {String me = 'u2'}) async {
    tester.view
      ..physicalSize = const Size(1600, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeAdminUsersRepository()
      ..usersToReturn = [testAdminUser.copyWith(phone: '+264 81 555 0101'), testAdminUser2];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminUsersRepositoryProvider.overrideWithValue(repo),
          currentUserIdProvider.overrideWithValue(me),
        ],
        child: const MaterialApp(home: Scaffold(body: UsersDesktopScreen())),
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('lists phone numbers and offers every account action', (tester) async {
    await pump(tester);
    expect(find.text('+264 81 555 0101'), findsOneWidget);
    await tester.tap(find.byTooltip('Manage Jane Doe'));
    await tester.pumpAndSettle();
    for (final label in ['Edit details', 'Set a new password', 'Suspend', 'Delete permanently']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('your own account can’t be suspended or deleted', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Manage Site Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Edit details'), findsOneWidget);
    expect(find.text('Suspend'), findsNothing);
    expect(find.text('Delete permanently'), findsNothing);
  });

  testWidgets('setting a password checks it, then sends it', (tester) async {
    final repo = await pump(tester);
    await tester.tap(find.byTooltip('Manage Jane Doe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set a new password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'New password'), 'short');
    await tester.enterText(find.widgetWithText(TextField, 'Type it again'), 'short');
    await tester.tap(find.widgetWithText(FilledButton, 'Set password'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(repo.managed, isEmpty);

    await tester.enterText(find.widgetWithText(TextField, 'New password'), 'BetterPass9');
    await tester.enterText(find.widgetWithText(TextField, 'Type it again'), 'BetterPass9');
    await tester.tap(find.widgetWithText(FilledButton, 'Set password'));
    await tester.pumpAndSettle();
    expect(repo.managed.single, isA<SetUserPassword>().having((a) => a.password, 'password', 'BetterPass9'));
  });

  testWidgets('deleting asks first and explains giving records are kept', (tester) async {
    final repo = await pump(tester);
    await tester.tap(find.byTooltip('Manage Jane Doe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete permanently'));
    await tester.pumpAndSettle();
    expect(find.textContaining('giving records stay'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete permanently'));
    await tester.pumpAndSettle();
    expect(repo.managed.single, isA<DeleteUser>().having((a) => a.userId, 'userId', 'u1'));
  });
}
