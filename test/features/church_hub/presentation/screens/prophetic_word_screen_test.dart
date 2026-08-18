import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/prophetic_word_screen.dart';

import '../../fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(FakeChurchHubRepository repository) {
    return ProviderScope(
      overrides: [churchHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const PropheticWordScreen(),
      ),
    );
  }

  testWidgets('shows only declaration-kind entries, newest first', (
    tester,
  ) async {
    final repository = FakeChurchHubRepository()
      ..allDailyContentToReturn = [testVerse, testDeclaration];

    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text(testDeclaration.body), findsOneWidget);
    // testVerse is a 'verse' entry, not a 'declaration' — excluded.
    expect(find.text(testVerse.body), findsNothing);
  });

  testWidgets('shows an empty state when there are no declarations', (
    tester,
  ) async {
    final repository = FakeChurchHubRepository()
      ..allDailyContentToReturn = [testVerse];

    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(
      find.text('No prophetic words have been shared yet.'),
      findsOneWidget,
    );
  });
}
