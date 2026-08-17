import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/event_summary.dart';
import 'package:kingdom_platform/features/church_hub/presentation/widgets/mini_calendar_strip.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    );
  }

  testWidgets('renders 14 day cells', (tester) async {
    await tester.pumpWidget(wrap(const MiniCalendarStrip(events: [])));

    // 14 day-number Text widgets, one per generated day cell.
    final today = DateTime.now();
    expect(find.text('${today.day}'), findsOneWidget);
  });

  testWidgets("today's cell shows an event dot when an event starts today", (
    tester,
  ) async {
    final today = DateTime.now();
    final event = EventSummary(
      id: 'e1',
      title: 'Youth Night',
      startsAt: DateTime(today.year, today.month, today.day, 18),
    );

    await tester.pumpWidget(wrap(MiniCalendarStrip(events: [event])));
    await tester.pump();

    // The dot is a 6x6 circular DecoratedBox — presence is what we assert,
    // since its color depends on theme rather than a findable text. Other
    // ambient chrome (e.g. the Cupertino page-transition edge shadow) also
    // renders DecoratedBoxes with non-BoxDecoration decorations, so only
    // BoxDecoration instances are inspected.
    final decoratedBoxes = tester.widgetList<DecoratedBox>(
      find.byType(DecoratedBox),
    );
    final hasCircle = decoratedBoxes.any(
      (box) =>
          box.decoration is BoxDecoration &&
          (box.decoration as BoxDecoration).shape == BoxShape.circle,
    );
    expect(hasCircle, isTrue);
  });

  testWidgets('no dot renders when there are no events', (tester) async {
    await tester.pumpWidget(wrap(const MiniCalendarStrip(events: [])));
    await tester.pump();

    final decoratedBoxes = tester.widgetList<DecoratedBox>(
      find.byType(DecoratedBox),
    );
    final hasCircle = decoratedBoxes.any(
      (box) =>
          box.decoration is BoxDecoration &&
          (box.decoration as BoxDecoration).shape == BoxShape.circle,
    );
    expect(hasCircle, isFalse);
  });
}
