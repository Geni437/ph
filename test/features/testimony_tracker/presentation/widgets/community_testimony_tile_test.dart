import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/widgets/community_testimony_tile.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  testWidgets('renders the poster name, title, and description', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CommunityTestimonyTile(testimony: testCommunityTestimony),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(testCommunityTestimony.posterName), findsOneWidget);
    expect(find.text(testCommunityTestimony.title!), findsOneWidget);
    expect(find.text(testCommunityTestimony.description), findsOneWidget);
  });

  testWidgets('omits the title row when there is no title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CommunityTestimonyTile(testimony: testPendingCommunityTestimony),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(testPendingCommunityTestimony.posterName), findsOneWidget);
    expect(find.text(testPendingCommunityTestimony.description), findsOneWidget);
  });
}
