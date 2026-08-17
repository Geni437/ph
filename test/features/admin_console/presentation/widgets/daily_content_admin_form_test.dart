import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/daily_content_admin_form.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/daily_content.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeChurchHubRepository repository,
    DailyContent? existingContent,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [churchHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: DailyContentAdminForm(
              existingContent: existingContent,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new entry', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Kind'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Reference (optional)'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing entry', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeChurchHubRepository(), existingContent: testVerse),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final bodyField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Body'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(bodyField.controller?.text, testVerse.body);
  });

  testWidgets(
    'shows a validation error when saving with no body',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(find.text('Body is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the entry',
    (tester) async {
      final repository = FakeChurchHubRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingContent: testVerse,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this entry?'), findsOneWidget);
      expect(repository.lastDeletedDailyContentId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedDailyContentId, testVerse.id);
      expect(savedCalled, isTrue);
    },
  );
}
