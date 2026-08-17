import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/domain/entities/community_testimony.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/widgets/admin_testimony_tile.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  Widget wrap(
    FakeTestimonyTrackerRepository repository,
    CommunityTestimony testimony,
  ) {
    return ProviderScope(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: AdminTestimonyTile(testimony: testimony)),
      ),
    );
  }

  testWidgets('renders the poster name and testimony description', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(FakeTestimonyTrackerRepository(), testPendingCommunityTestimony),
    );
    await tester.pumpAndSettle();

    expect(find.text(testPendingCommunityTestimony.posterName), findsOneWidget);
    expect(
      find.text(testPendingCommunityTestimony.description),
      findsOneWidget,
    );
  });

  testWidgets('shows an Approve button and "Reject" for a pending testimony', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(FakeTestimonyTrackerRepository(), testPendingCommunityTestimony),
    );
    await tester.pumpAndSettle();

    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Remove'), findsNothing);
  });

  testWidgets(
    'shows "Remove" instead of Approve for an already-approved testimony',
    (tester) async {
      await tester.pumpWidget(
        wrap(FakeTestimonyTrackerRepository(), testCommunityTestimony),
      );
      await tester.pumpAndSettle();

      expect(find.text('Approve'), findsNothing);
      expect(find.text('Remove'), findsOneWidget);
    },
  );

  testWidgets('tapping Approve approves the testimony via the repository', (
    tester,
  ) async {
    final repository = FakeTestimonyTrackerRepository();
    await tester.pumpWidget(wrap(repository, testPendingCommunityTestimony));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(repository.lastApprovedId, testPendingCommunityTestimony.id);
  });

  testWidgets(
    'tapping Reject opens a confirm dialog; confirming deletes the testimony',
    (tester) async {
      final repository = FakeTestimonyTrackerRepository();
      await tester.pumpWidget(wrap(repository, testPendingCommunityTestimony));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reject'));
      await tester.pumpAndSettle();

      expect(find.text('Reject testimony?'), findsOneWidget);
      expect(repository.lastDeletedId, isNull);

      // The destructive confirm action is an ElevatedButton, not the
      // TextButton an AlertDialog would use.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Reject'));
      await tester.pumpAndSettle();

      expect(repository.lastDeletedId, testPendingCommunityTestimony.id);
    },
  );
}
