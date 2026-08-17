import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/event_admin_form.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/domain/entities/event.dart';

import '../../../events/fakes/fake_events_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeEventsRepository repository,
    Event? existingEvent,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [eventsRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: EventAdminForm(
              existingEvent: existingEvent,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new event', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeEventsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Starts at'), findsOneWidget);
    expect(find.text('Ends at (optional)'), findsOneWidget);
    expect(find.text('Location (optional)'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing event', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeEventsRepository(), existingEvent: testEvent),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final titleField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Title'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(titleField.controller?.text, testEvent.title);
  });

  testWidgets('shows a validation error when saving with no title', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(repository: FakeEventsRepository()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Publish'));
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Title is required.'), findsOneWidget);
  });

  testWidgets(
    'shows a validation error when no start date is set',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeEventsRepository()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Title'),
              matching: find.byType(TextFormField),
            )
            .first,
        'A New Event',
      );
      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(find.text('Start date & time is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the event',
    (tester) async {
      final repository = FakeEventsRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingEvent: testEvent,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this event?'), findsOneWidget);
      expect(repository.lastDeletedEventId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedEventId, testEvent.id);
      expect(savedCalled, isTrue);
    },
  );
}
