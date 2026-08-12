import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/ministries/presentation/widgets/ministry_card.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  Widget wrap(VoidCallback onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: MinistryCard(ministry: testMinistry, onTap: onTap)),
    );
  }

  testWidgets('renders the ministry name, location, and category', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(() {}));
    await tester.pumpAndSettle();

    expect(find.text(testMinistry.name), findsOneWidget);
    expect(find.text(testMinistry.location!), findsOneWidget);
    expect(find.text(testMinistry.categoryName!), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(wrap(() => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(MinistryCard));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
