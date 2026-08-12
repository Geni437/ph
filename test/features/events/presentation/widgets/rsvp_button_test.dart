import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/presentation/widgets/rsvp_button.dart';

import '../../fakes/fake_events_repository.dart';

void main() {
  Widget wrap(FakeEventsRepository repository) {
    return ProviderScope(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: RsvpButton(eventId: testEvent.id)),
      ),
    );
  }

  testWidgets('shows no guest stepper before any RSVP is made', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeEventsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Going'), findsOneWidget);
    expect(find.text('Not Going'), findsOneWidget);
    expect(find.text('Guests'), findsNothing);
  });

  testWidgets('tapping Going saves the RSVP and reveals the guest stepper', (
    tester,
  ) async {
    final repository = FakeEventsRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();

    expect(find.text("You're Going"), findsOneWidget);
    expect(find.text('Guests'), findsOneWidget);
    expect(repository.rsvps[testEvent.id]?.status.name, 'going');
  });

  testWidgets('tapping the + button increases the guest count', (
    tester,
  ) async {
    final repository = FakeEventsRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();

    expect(repository.rsvps[testEvent.id]?.guestCount, 1);
  });

  testWidgets('tapping Not Going hides the guest stepper', (tester) async {
    final repository = FakeEventsRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not Going'));
    await tester.pumpAndSettle();

    expect(find.text('Guests'), findsNothing);
  });
}
