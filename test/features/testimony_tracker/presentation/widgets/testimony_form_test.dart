import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/widgets/testimony_form.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  Widget wrap({
    required FakeTestimonyTrackerRepository repository,
    Testimony? existingTestimony,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TestimonyForm(
              existingTestimony: existingTestimony,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows a validation error when saving an empty description', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeTestimonyTrackerRepository()),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Testimony'));
    await tester.tap(find.text('Save Testimony'));
    await tester.pumpAndSettle();

    expect(find.text('Please share your testimony.'), findsOneWidget);
  });

  testWidgets('no Delete button when creating a new testimony', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeTestimonyTrackerRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete Testimony'), findsNothing);
  });

  testWidgets(
    'the "Share publicly" toggle defaults to on for a new testimony',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(repository: FakeTestimonyTrackerRepository()),
      );
      await tester.pumpAndSettle();

      final SwitchListTile toggle = tester.widget(find.byType(SwitchListTile));
      expect(toggle.value, isTrue);
    },
  );

  testWidgets('shows a Delete button when editing an existing testimony', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeTestimonyTrackerRepository(),
        existingTestimony: testTestimony,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete Testimony'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets(
    'entering a description and saving creates a testimony via the '
    'repository',
    (tester) async {
      final repository = FakeTestimonyTrackerRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(repository: repository, onSaved: () => savedCalled = true),
      );
      await tester.pumpAndSettle();

      final descriptionField = find.byType(TextFormField).at(1);
      await tester.enterText(descriptionField, 'God healed me completely.');
      await tester.ensureVisible(find.text('Save Testimony'));
      await tester.tap(find.text('Save Testimony'));
      await tester.pumpAndSettle();

      expect(repository.lastCreatedUserId, 'u1');
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the testimony',
    (tester) async {
      final repository = FakeTestimonyTrackerRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingTestimony: testTestimony,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete Testimony'));
      await tester.tap(find.text('Delete Testimony'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this testimony?'), findsOneWidget);
      expect(repository.lastDeletedId, isNull);

      // The destructive confirm action is an ElevatedButton, not the
      // TextButton an AlertDialog would use.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(repository.lastDeletedId, testTestimony.id);
      expect(savedCalled, isTrue);
    },
  );
}
