import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/admin_prayer_request.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/widgets/admin_prayer_request_tile.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

import '../../fakes/fake_prayer_requests_repository.dart';

void main() {
  Widget wrap({
    required bool isAdmin,
    required FakePrayerRequestsRepository repository,
    required AdminPrayerRequest request,
  }) {
    return ProviderScope(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('admin1'),
        currentProfileProvider.overrideWith(
          (ref) async => Profile(
            id: 'admin1',
            displayName: 'Admin',
            role: isAdmin ? UserRole.admin : UserRole.member,
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: AdminPrayerRequestTile(request: request)),
      ),
    );
  }

  testWidgets('shows "Anonymous" for an anonymous request', (tester) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: true,
        repository: FakePrayerRequestsRepository(),
        request: testAnonymousAdminPrayerRequest,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Anonymous'), findsOneWidget);
  });

  testWidgets('shows the requester name for a non-anonymous request', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: true,
        repository: FakePrayerRequestsRepository(),
        request: testAdminPrayerRequest,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jane Doe'), findsOneWidget);
  });

  testWidgets('an admin sees status chips and a reply field', (tester) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: true,
        repository: FakePrayerRequestsRepository(),
        request: testAdminPrayerRequest,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Send Reply'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Answered'), findsOneWidget);
  });

  testWidgets('a non-admin (leader) sees a read-only status, no reply field', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: false,
        repository: FakePrayerRequestsRepository(),
        request: testAdminPrayerRequest,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Send Reply'), findsNothing);
    expect(find.text('Status: Received'), findsOneWidget);
  });

  testWidgets('tapping a status chip calls setStatus on the repository', (
    tester,
  ) async {
    final repository = FakePrayerRequestsRepository();
    await tester.pumpWidget(
      wrap(isAdmin: true, repository: repository, request: testAdminPrayerRequest),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Praying'));
    await tester.pumpAndSettle();

    expect(repository.lastStatusArgs?.id, testAdminPrayerRequest.id);
  });

  testWidgets('tapping Send Reply with an empty/whitespace reply does not '
      'submit', (tester) async {
    final repository = FakePrayerRequestsRepository();
    await tester.pumpWidget(
      wrap(isAdmin: true, repository: repository, request: testAdminPrayerRequest),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Send Reply'));
    await tester.pumpAndSettle();

    expect(repository.lastReplyArgs, isNull);
  });
}
