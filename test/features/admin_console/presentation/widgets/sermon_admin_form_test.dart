import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/sermon_admin_form.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/sermon.dart';

import '../../../live_church/fakes/fake_live_church_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeLiveChurchRepository repository,
    Sermon? existingSermon,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [liveChurchRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SermonAdminForm(
              existingSermon: existingSermon,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new sermon', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeLiveChurchRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Speaker (optional)'), findsOneWidget);
    expect(find.text('Series (optional)'), findsOneWidget);
    expect(find.text('Video URL (optional)'), findsOneWidget);
    expect(
      find.text('Audio URL (optional) — makes this a podcast episode'),
      findsOneWidget,
    );
    expect(find.text('Featured on the home dashboard'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing sermon', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeLiveChurchRepository(), existingSermon: testSermon),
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
    expect(titleField.controller?.text, testSermon.title);
  });

  testWidgets(
    'shows a validation error when saving with no title',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeLiveChurchRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'shows a validation error when neither video nor audio URL is set',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeLiveChurchRepository()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Title'),
              matching: find.byType(TextFormField),
            )
            .first,
        'A New Sermon',
      );
      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(
        find.text('Add a video URL, an audio URL, or both.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'entering a title and audio URL saves and calls onSaved',
    (tester) async {
      final repository = FakeLiveChurchRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Title'),
              matching: find.byType(TextFormField),
            )
            .first,
        'A New Podcast Episode',
      );
      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(
                PremiumTextField,
                'Audio URL (optional) — makes this a podcast episode',
              ),
              matching: find.byType(TextFormField),
            )
            .first,
        'https://example.com/episode.mp3',
      );
      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(repository.lastSaveArgs?.id, isNull);
      expect(repository.lastSaveArgs?.data['title'], 'A New Podcast Episode');
      expect(
        repository.lastSaveArgs?.data['audio_url'],
        'https://example.com/episode.mp3',
      );
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the sermon',
    (tester) async {
      final repository = FakeLiveChurchRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingSermon: testSermon,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this sermon?'), findsOneWidget);
      expect(repository.lastDeletedSermonId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedSermonId, testSermon.id);
      expect(savedCalled, isTrue);
    },
  );
}
