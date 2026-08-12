import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/presentation/widgets/sermon_card.dart';

import '../../fakes/fake_live_church_repository.dart';

void main() {
  Widget wrap(VoidCallback onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SermonCard(sermon: testSermon, onTap: onTap),
      ),
    );
  }

  testWidgets('renders the sermon title and speaker', (tester) async {
    await tester.pumpWidget(wrap(() {}));
    await tester.pumpAndSettle();

    expect(find.text(testSermon.title), findsOneWidget);
    expect(find.text(testSermon.speaker!), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(wrap(() => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SermonCard));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
