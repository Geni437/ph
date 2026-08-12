import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/presentation/screens/forgot_password_screen.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(FakeAuthRepository repository) {
    return ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const ForgotPasswordScreen(),
      ),
    );
  }

  testWidgets('submitting an empty email shows a validation error', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeAuthRepository()));

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();

    // findsWidgets, not findsOneWidget: TextFormField also renders its own
    // (visually suppressed) validator error text alongside this widget's
    // own visible one.
    expect(find.text('Enter your email address.'), findsWidgets);
  });

  testWidgets('a successful send shows the confirmation state', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeAuthRepository()));

    await tester.enterText(
      find.byType(TextFormField),
      'member@kingdomplatform.app',
    );
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(find.text('Check your email'), findsOneWidget);
    expect(
      find.textContaining('member@kingdomplatform.app'),
      findsOneWidget,
    );
  });
}
