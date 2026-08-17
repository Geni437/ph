import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/fund_admin_form.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/fund.dart';

import '../../../giving/fakes/fake_giving_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeGivingRepository repository,
    Fund? existingFund,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [givingRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: FundAdminForm(
              existingFund: existingFund,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new fund', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeGivingRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Sort Order'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Goal amount in dollars (optional)'), findsOneWidget);
    expect(find.text('Campaign ends at (optional)'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing fund', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeGivingRepository(), existingFund: testFund),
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
    expect(nameField.controller?.text, testFund.name);
  });

  testWidgets(
    'shows a validation error when saving with no name',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeGivingRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'entering a name and a goal amount converts it to cents',
    (tester) async {
      final repository = FakeGivingRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(repository: repository, onSaved: () => savedCalled = true),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Name'),
              matching: find.byType(TextFormField),
            )
            .first,
        'Building Fund',
      );
      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(
                PremiumTextField,
                'Goal amount in dollars (optional)',
              ),
              matching: find.byType(TextFormField),
            )
            .first,
        '5000',
      );
      await tester.ensureVisible(find.text('Publish'));
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      expect(repository.lastSaveArgs?.data['name'], 'Building Fund');
      expect(repository.lastSaveArgs?.data['goal_amount_cents'], 500000);
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the fund',
    (tester) async {
      final repository = FakeGivingRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingFund: testFund,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this fund?'), findsOneWidget);
      expect(repository.lastDeletedFundId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedFundId, testFund.id);
      expect(savedCalled, isTrue);
    },
  );
}
