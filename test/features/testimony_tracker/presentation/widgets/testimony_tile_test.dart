import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/testimony_tracker/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/widgets/testimony_tile.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  Widget wrap(Testimony testimony, VoidCallback onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: TestimonyTile(testimony: testimony, onTap: onTap)),
    );
  }

  testWidgets('renders the title and a "Public" status when approved', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(testTestimony, () {}));
    await tester.pumpAndSettle();

    expect(find.text(testTestimony.title!), findsOneWidget);
    expect(find.text('Public'), findsOneWidget);
  });

  testWidgets('shows "Pending Review" when public but not yet approved', (
    tester,
  ) async {
    final testimony = testTestimony.copyWith(isApproved: false);
    await tester.pumpWidget(wrap(testimony, () {}));
    await tester.pumpAndSettle();

    expect(find.text('Pending Review'), findsOneWidget);
  });

  testWidgets('shows "Private" when not public, regardless of approval', (
    tester,
  ) async {
    final testimony = testTestimony.copyWith(isPublic: false);
    await tester.pumpWidget(wrap(testimony, () {}));
    await tester.pumpAndSettle();

    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('falls back to "Untitled testimony" when there is no title', (
    tester,
  ) async {
    final testimony = testTestimony.copyWith(title: null);
    await tester.pumpWidget(wrap(testimony, () {}));
    await tester.pumpAndSettle();

    expect(find.text('Untitled testimony'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(wrap(testTestimony, () => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TestimonyTile));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
