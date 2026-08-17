import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_catalog_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/domain/catalog_table_spec.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/admin_catalog_form.dart';

import '../../fakes/fake_admin_catalog_repository.dart';

void main() {
  Widget wrap({
    required FakeAdminCatalogRepository repository,
    required CatalogTableSpec spec,
    Map<String, dynamic>? existingRow,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [adminCatalogRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdminCatalogForm(
              spec: spec,
              existingRow: existingRow,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders a text field and a sort-order field for a plain spec', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeAdminCatalogRepository(), spec: testPlainSpec),
    );
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Sort Order'), findsOneWidget);
  });

  testWidgets(
    'renders every field type for a full spec, including a populated '
    'foreign-key dropdown',
    (tester) async {
      await tester.pumpWidget(
        wrap(repository: FakeAdminCatalogRepository(), spec: testFullSpec),
      );
      await tester.pumpAndSettle();

      expect(find.text('Course'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Notes (optional)'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsOneWidget);
      // The dropdown's closed state only ever shows the *selected* item
      // (none, here) — assert on the underlying DropdownButton's populated
      // `items` list directly (DropdownButtonFormField itself doesn't
      // expose `items` as a public field) rather than on rendered text,
      // which only appears once the popup is opened.
      final dropdown = tester.widget<DropdownButton<String>>(
        find.byType(DropdownButton<String>),
      );
      expect(dropdown.items, hasLength(1));
      expect(dropdown.items!.single.value, testPlainRow['id']);
    },
  );

  testWidgets(
    'shows a message instead of a dropdown when the foreign-key table '
    'has no rows yet',
    (tester) async {
      final repository = FakeAdminCatalogRepository()
        ..rowsByTable = {testPlainSpec.table: []};
      await tester.pumpWidget(wrap(repository: repository, spec: testFullSpec));
      await tester.pumpAndSettle();

      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.textContaining('create a'), findsOneWidget);
    },
  );

  testWidgets('no Delete button when creating a new row', (tester) async {
    await tester.pumpWidget(
      wrap(repository: FakeAdminCatalogRepository(), spec: testPlainSpec),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('shows a Delete button when editing an existing row', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeAdminCatalogRepository(),
        spec: testPlainSpec,
        existingRow: testPlainRow,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets(
    'shows a validation error when saving a plain spec with an empty name',
    (tester) async {
      await tester.pumpWidget(
        wrap(repository: FakeAdminCatalogRepository(), spec: testPlainSpec),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required.'), findsOneWidget);
    },
  );

  testWidgets('entering a name and saving creates a row via the repository', (
    tester,
  ) async {
    final repository = FakeAdminCatalogRepository();
    var savedCalled = false;
    await tester.pumpWidget(
      wrap(
        repository: repository,
        spec: testPlainSpec,
        onSaved: () => savedCalled = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'New Item');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.lastSaveArgs?.table, testPlainSpec.table);
    expect(repository.lastSaveArgs?.id, isNull);
    expect(repository.lastSaveArgs?.data['name'], 'New Item');
    expect(savedCalled, isTrue);
  });

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the row',
    (tester) async {
      final repository = FakeAdminCatalogRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          spec: testPlainSpec,
          existingRow: testPlainRow,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this item?'), findsOneWidget);
      expect(repository.lastDeleteArgs, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeleteArgs?.id, testPlainRow['id']);
      expect(savedCalled, isTrue);
    },
  );
}
