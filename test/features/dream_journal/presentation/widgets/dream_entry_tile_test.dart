import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/dream_entry.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/widgets/dream_entry_tile.dart';

import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  Widget wrap(DreamEntry entry, VoidCallback onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: DreamEntryTile(entry: entry, onTap: onTap)),
    );
  }

  testWidgets('renders the title, mood, and tag', (tester) async {
    await tester.pumpWidget(wrap(testDreamEntry, () {}));
    await tester.pumpAndSettle();

    expect(find.text(testDreamEntry.title!), findsOneWidget);
    expect(find.text('Peaceful'), findsOneWidget);
    expect(find.text(testDreamEntry.tagName!), findsOneWidget);
  });

  testWidgets('falls back to "Untitled dream" when there is no title', (
    tester,
  ) async {
    final entry = testDreamEntry.copyWith(title: null);
    await tester.pumpWidget(wrap(entry, () {}));
    await tester.pumpAndSettle();

    expect(find.text('Untitled dream'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(wrap(testDreamEntry, () => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DreamEntryTile));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
