import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/bible_books.dart';
import '../providers/bible_reader_provider.dart';
import '../widgets/highlightable_verse_text.dart';

/// One chapter of the standalone Bible reader — real verse text via
/// [bibleChapterProvider], reusing `HighlightableVerseText` so a verse
/// highlighted/noted here is the same one shown from Bible Study's
/// Scripture step.
class BibleChapterScreen extends ConsumerWidget {
  const BibleChapterScreen({required this.book, required this.chapter, super.key});

  final String book;
  final int chapter;

  int get _chapterCount =>
      bibleBooks.firstWhere((b) => b.$1 == book).$2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncPassage = ref.watch(bibleChapterProvider(book, chapter));
    final bool hasPrevious = chapter > 1;
    final bool hasNext = chapter < _chapterCount;

    return PremiumScaffold(
      title: '$book $chapter',
      body: SafeArea(
        child: MaxWidthCenter(
          child: Column(
            children: [
              Expanded(
                child: asyncPassage.when(
                  data: (passage) => SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final verse in passage.verses)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: HighlightableVerseText(
                              book: book,
                              chapter: chapter,
                              verse: verse,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Text from bible-api.com${passage.translationName.isEmpty ? '' : ' (${passage.translationName})'}.',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Couldn't load $book $chapter.",
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            onPressed: () => ref.invalidate(
                              bibleChapterProvider(book, chapter),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: hasPrevious
                            ? () => context.pushReplacement(
                                AppRoutes.bibleChapter(book, chapter - 1),
                              )
                            : null,
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadii.lgRadius,
                          ),
                        ),
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: hasNext
                            ? () => context.pushReplacement(
                                AppRoutes.bibleChapter(book, chapter + 1),
                              )
                            : null,
                        style: FilledButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadii.lgRadius,
                          ),
                        ),
                        child: const Text('Next'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
