import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/announcement_admin_form.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/announcement.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeChurchHubRepository repository,
    Announcement? existingAnnouncement,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [churchHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AnnouncementAdminForm(
              existingAnnouncement: existingAnnouncement,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new announcement', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeChurchHubRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Pin to the top of the dashboard'), findsOneWidget);
    expect(find.text('Published at'), findsOneWidget);
    expect(find.text('Expires at (optional)'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing announcement', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeChurchHubRepository(),
        existingAnnouncement: testAnnouncement,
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
    expect(titleField.controller?.text, testAnnouncement.title);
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
    'entering a title and body saves and calls onSaved',
    (tester) async {
      final repository = FakeChurchHubRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(repository: repository, onSaved: () => savedCalled = true),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Title'),
              matching: find.byType(TextFormField),
            )
            .first,
        'Potluck Sunday',
      );
      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Body'),
              matching: find.byType(TextFormField),
            )
            .first,
        'Bring a dish to share.',
      );
      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(repository.lastSaveArgs?.id, isNull);
      expect(repository.lastSaveArgs?.data['title'], 'Potluck Sunday');
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the '
    'announcement',
    (tester) async {
      final repository = FakeChurchHubRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingAnnouncement: testAnnouncement,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this announcement?'), findsOneWidget);
      expect(repository.lastDeletedAnnouncementId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedAnnouncementId, testAnnouncement.id);
      expect(savedCalled, isTrue);
    },
  );
}
