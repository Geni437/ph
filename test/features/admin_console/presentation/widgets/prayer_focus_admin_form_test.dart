import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/prayer_focus_admin_form.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/prayer_focus.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeChurchHubRepository repository,
    PrayerFocus? existingFocus,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [churchHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PrayerFocusAdminForm(
              existingFocus: existingFocus,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new prayer focus', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Week starting'), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing prayer focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeChurchHubRepository(),
        existingFocus: testPrayerFocus,
      ),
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
    expect(titleField.controller?.text, testPrayerFocus.title);
  });

  testWidgets(
    'shows a validation error when saving with no title',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the '
    'prayer focus',
    (tester) async {
      final repository = FakeChurchHubRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingFocus: testPrayerFocus,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this prayer focus?'), findsOneWidget);
      expect(repository.lastDeletedPrayerFocusId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedPrayerFocusId, testPrayerFocus.id);
      expect(savedCalled, isTrue);
    },
  );
}
