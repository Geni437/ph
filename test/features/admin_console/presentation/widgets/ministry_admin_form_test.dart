import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/ministry_admin_form.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry.dart';

import '../../../ministries/fakes/fake_ministries_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeMinistriesRepository repository,
    Ministry? existingMinistry,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [ministriesRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: MinistryAdminForm(
              existingMinistry: existingMinistry,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new ministry', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeMinistriesRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Meeting schedule (optional)'), findsOneWidget);
    expect(find.text('Location (optional)'), findsOneWidget);
    expect(find.text('Leader (optional)'), findsOneWidget);
    expect(find.text('Not assigned'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing ministry', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeMinistriesRepository(), existingMinistry: testMinistry),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final nameField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Name'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(nameField.controller?.text, testMinistry.name);
  });

  testWidgets(
    'shows a validation error when saving with no name',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeMinistriesRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the ministry',
    (tester) async {
      final repository = FakeMinistriesRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingMinistry: testMinistry,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this ministry?'), findsOneWidget);
      expect(repository.lastDeletedMinistryId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedMinistryId, testMinistry.id);
      expect(savedCalled, isTrue);
    },
  );
}
