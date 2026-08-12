import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_button.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/presentation/screens/register_screen.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final submitButton = find.descendant(
    of: find.byType(PremiumButton),
    matching: find.text('Create Account'),
  );

  Widget wrap(FakeAuthRepository repository) {
    return ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(theme: AppTheme.light, home: const RegisterScreen()),
    );
  }

  testWidgets('submitting an empty form shows validation errors', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeAuthRepository()));

    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    // findsWidgets, not findsOneWidget: TextFormField also renders its own
    // (visually suppressed) validator error text alongside this widget's
    // own visible one.
    expect(find.text('Enter your name.'), findsWidgets);
    expect(find.text('Enter your email address.'), findsWidgets);
    expect(find.text('Enter a password.'), findsWidgets);
    expect(find.text('Re-enter your password.'), findsWidgets);
  });

  testWidgets('mismatched confirm-password shows an error', (tester) async {
    await tester.pumpWidget(wrap(FakeAuthRepository()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ann');
    await tester.enterText(fields.at(1), 'member@kingdomplatform.app');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'different-password');

    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsWidgets);
  });
}
