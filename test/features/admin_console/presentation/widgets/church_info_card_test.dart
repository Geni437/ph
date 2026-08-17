import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/church_settings_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/church_info_card.dart';

import '../../fakes/fake_church_settings_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(FakeChurchSettingsRepository repository) {
    return ProviderScope(
      overrides: [
        churchSettingsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: ChurchInfoCard(settings: testChurchSettings),
          ),
        ),
      ),
    );
  }

  testWidgets('prefills every field from the current settings', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeChurchSettingsRepository()));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Church Name'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(nameField.controller?.text, testChurchSettings.churchName);
  });

  testWidgets(
    'shows a validation error when saving with an empty church name',
    (tester) async {
      await tester.pumpWidget(wrap(FakeChurchSettingsRepository()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Church Name'),
              matching: find.byType(TextFormField),
            )
            .first,
        '',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Church name is required.'), findsOneWidget);
    },
  );

  testWidgets('editing and saving forwards the data to the repository', (
    tester,
  ) async {
    final repository = FakeChurchSettingsRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.enterText(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Church Name'),
            matching: find.byType(TextFormField),
          )
          .first,
      'Edited Church Name',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.lastUpdateData?['church_name'], 'Edited Church Name');
  });
}
