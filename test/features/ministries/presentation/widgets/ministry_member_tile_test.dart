import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/presentation/widgets/ministry_member_tile.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  Widget wrap(FakeMinistriesRepository repository, Widget child) {
    return ProviderScope(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('leader-1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('a pending row shows Approve and Decline icon buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        FakeMinistriesRepository(),
        MinistryMemberTile(
          ministryId: testMinistry.id,
          member: testPendingMember,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Approve'), findsOneWidget);
    expect(find.byTooltip('Decline'), findsOneWidget);
    expect(find.text('Remove'), findsNothing);
  });

  testWidgets('an approved row shows a Remove text button', (tester) async {
    await tester.pumpWidget(
      wrap(
        FakeMinistriesRepository(),
        MinistryMemberTile(
          ministryId: testMinistry.id,
          member: testApprovedMember,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Remove'), findsOneWidget);
    expect(find.byTooltip('Approve'), findsNothing);
  });

  testWidgets('tapping Approve calls decideMembership on the repository', (
    tester,
  ) async {
    final repository = FakeMinistriesRepository();
    await tester.pumpWidget(
      wrap(
        repository,
        MinistryMemberTile(
          ministryId: testMinistry.id,
          member: testPendingMember,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Approve'));
    await tester.pumpAndSettle();

    expect(repository.decideMembershipCallCount, 1);
  });

  testWidgets(
    'tapping Remove opens a confirm dialog; confirming removes the member',
    (tester) async {
      final repository = FakeMinistriesRepository();
      await tester.pumpWidget(
        wrap(
          repository,
          MinistryMemberTile(
            ministryId: testMinistry.id,
            member: testApprovedMember,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(find.text('Remove member?'), findsOneWidget);
      expect(repository.removeMemberCallCount, 0);

      // The destructive confirm action is an ElevatedButton, not the
      // TextButton an AlertDialog would use.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(repository.removeMemberCallCount, 1);
    },
  );
}
