import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_catalog_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/admin_catalog_list_screen.dart';

import '../../fakes/fake_admin_catalog_repository.dart';

void main() {
  Widget wrap(FakeAdminCatalogRepository repository) {
    return ProviderScope(
      overrides: [adminCatalogRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const AdminCatalogListScreen(spec: testPlainSpec),
      ),
    );
  }

  testWidgets('renders the plural label and each row title', (tester) async {
    await tester.pumpWidget(wrap(FakeAdminCatalogRepository()));
    await tester.pumpAndSettle();

    expect(find.text(testPlainSpec.pluralLabel), findsOneWidget);
    expect(find.text(testPlainRow['name'] as String), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no rows', (tester) async {
    final repository = FakeAdminCatalogRepository()
      ..rowsByTable = {testPlainSpec.table: []};
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.textContaining('No items yet'), findsOneWidget);
  });

  testWidgets(
    "tapping a row's delete button opens a confirm dialog; confirming "
    'deletes it',
    (tester) async {
      final repository = FakeAdminCatalogRepository();
      await tester.pumpWidget(wrap(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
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
    },
  );
}
