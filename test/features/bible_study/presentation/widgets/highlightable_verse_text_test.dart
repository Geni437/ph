import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/verse_highlight_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/highlight_color.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/scripture_passage.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/verse_highlight.dart';
import 'package:kingdom_platform/features/bible_study/presentation/widgets/highlightable_verse_text.dart';

import '../../fakes/fake_verse_highlight_repository.dart';

void main() {
  const verse = ScriptureVerse(number: 16, text: 'For God so loved the world.');

  Widget wrap(FakeVerseHighlightRepository repository) {
    return ProviderScope(
      overrides: [
        verseHighlightRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HighlightableVerseText(book: 'John', chapter: 3, verse: verse),
        ),
      ),
    );
  }

  testWidgets('renders the verse text with no highlight by default', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeVerseHighlightRepository()));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('For God so loved the world.', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('long-press then tapping a color sets the highlight', (
    tester,
  ) async {
    final repository = FakeVerseHighlightRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.longPress(find.byType(HighlightableVerseText));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('highlight-color-green')));
    await tester.pumpAndSettle();

    expect(repository.highlights, hasLength(1));
    expect(repository.highlights.single.verse, 16);
    expect(repository.highlights.single.color, HighlightColor.green);
  });

  testWidgets(
    'long-press then tapping the already-selected color removes it',
    (tester) async {
      final repository = FakeVerseHighlightRepository()
        ..highlights.add(
          const VerseHighlight(
            id: 'John-3-16',
            book: 'John',
            chapter: 3,
            verse: 16,
            color: HighlightColor.yellow,
          ),
        );
      await tester.pumpWidget(wrap(repository));
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(HighlightableVerseText));
      await tester.pumpAndSettle();

      // The selected swatch renders a check icon — tap it to toggle off.
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      expect(repository.highlights, isEmpty);
    },
  );
}
