import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry_membership.dart';
import 'package:kingdom_platform/features/ministries/presentation/widgets/membership_button.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  Widget wrap(FakeMinistriesRepository repository) {
    return ProviderScope(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: MembershipButton(ministryId: testMinistry.id)),
      ),
    );
  }

  testWidgets('shows "Request to Join" when the user has never requested', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeMinistriesRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Request to Join'), findsOneWidget);
  });

  testWidgets('shows "Request Sent" when pending', (tester) async {
    final repository = FakeMinistriesRepository();
    repository.memberships[testMinistry.id] = MinistryMembership(
      ministryId: testMinistry.id,
      status: MembershipStatus.pending,
    );
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent'), findsOneWidget);
  });

  testWidgets('shows "Leave" when approved', (tester) async {
    final repository = FakeMinistriesRepository();
    repository.memberships[testMinistry.id] = MinistryMembership(
      ministryId: testMinistry.id,
      status: MembershipStatus.approved,
    );
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('Leave'), findsOneWidget);
  });

  testWidgets('shows a re-request prompt when declined', (tester) async {
    final repository = FakeMinistriesRepository();
    repository.memberships[testMinistry.id] = MinistryMembership(
      ministryId: testMinistry.id,
      status: MembershipStatus.declined,
    );
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('Declined — Request Again'), findsOneWidget);
  });

  testWidgets('tapping "Request to Join" saves the request', (tester) async {
    final repository = FakeMinistriesRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Request to Join'));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent'), findsOneWidget);
    expect(
      repository.memberships[testMinistry.id]?.status,
      MembershipStatus.pending,
    );
  });
}
