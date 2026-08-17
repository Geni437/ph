import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/service_time_admin_form.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/service_time.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeChurchHubRepository repository,
    ServiceTime? existingServiceTime,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [churchHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ServiceTimeAdminForm(
              existingServiceTime: existingServiceTime,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new service time', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Label'), findsOneWidget);
    expect(find.text('Day of week'), findsOneWidget);
    expect(find.text('Start time (24h HH:MM)'), findsOneWidget);
    expect(find.text('Location (optional)'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing service time', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeChurchHubRepository(),
        existingServiceTime: testServiceTime,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final labelField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Label'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(labelField.controller?.text, testServiceTime.label);
  });

  testWidgets(
    'shows a validation error when saving with no label',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Add'));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Label is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'shows a validation error for a malformed start time',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Label'),
              matching: find.byType(TextFormField),
            )
            .first,
        'Sunday Worship',
      );
      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(
                PremiumTextField,
                'Start time (24h HH:MM)',
              ),
              matching: find.byType(TextFormField),
            )
            .first,
        'not a time',
      );
      await tester.ensureVisible(find.text('Add'));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(
        find.text('Start time must be in HH:MM (24h) format.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the '
    'service time',
    (tester) async {
      final repository = FakeChurchHubRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingServiceTime: testServiceTime,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this service time?'), findsOneWidget);
      expect(repository.lastDeletedServiceTimeId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedServiceTimeId, testServiceTime.id);
      expect(savedCalled, isTrue);
    },
  );
}
