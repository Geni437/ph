import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/events/presentation/widgets/event_card.dart';

import '../../fakes/fake_events_repository.dart';

void main() {
  Widget wrap(VoidCallback onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: EventCard(event: testEvent, onTap: onTap)),
    );
  }

  testWidgets('renders the event title, location, and category', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(() {}));
    await tester.pumpAndSettle();

    expect(find.text(testEvent.title), findsOneWidget);
    expect(find.text(testEvent.location!), findsOneWidget);
    expect(find.text(testEvent.categoryName!), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(wrap(() => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
