import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/bible_books.dart';
import '../../domain/entities/scripture_passage.dart';
import '../providers/bible_reader_provider.dart';
import '../providers/tts_narration_controller.dart';
import '../providers/tts_narration_state.dart';
import '../widgets/highlightable_verse_text.dart';
import '../widgets/tts_control_bar.dart';

/// One chapter of the standalone Bible reader — real verse text via
/// [bibleChapterProvider], reusing `HighlightableVerseText` so a verse
/// highlighted/noted here is the same one shown from Bible Study's
/// Scripture step.
///
/// Listen reads the chapter aloud (its title, then verse by verse) and
/// carries on into the next chapter when it finishes, like an audio Bible.
class BibleChapterScreen extends ConsumerStatefulWidget {
  const BibleChapterScreen({
    required this.book,
    required this.chapter,
    this.autoplay = false,
    super.key,
  });

  final String book;
  final int chapter;

  /// Start reading aloud as soon as the text loads (set when the previous
  /// chapter's reading ran into this one).
  final bool autoplay;

  @override
  ConsumerState<BibleChapterScreen> createState() => _BibleChapterScreenState();
}

class _BibleChapterScreenState extends ConsumerState<BibleChapterScreen> {
  bool _autoplayDone = false;

  String get book => widget.book;
  int get chapter => widget.chapter;
  int get _chapterCount => bibleBooks.firstWhere((b) => b.$1 == book).$2;

  @override
  void initState() {
    super.initState();
    // Opening a chapter by hand stops a reading still going from the last one.
    if (!widget.autoplay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted)
          unawaited(ref.read(ttsNarrationControllerProvider.notifier).stop());
      });
    }
  }

  List<String> _segments(ScripturePassage passage) => [
    '$book, chapter $chapter.',
    for (final verse in passage.verses) verse.text,
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncPassage = ref.watch(bibleChapterProvider(book, chapter));
    final bool hasPrevious = chapter > 1;
    final bool hasNext = chapter < _chapterCount;
    final List<String>? segments = asyncPassage.whenOrNull(data: _segments);

    // A reading that ran to the end of this chapter carries on into the next.
    ref.listen(ttsNarrationControllerProvider, (previous, next) {
      final bool finished =
          previous?.status == TtsPlaybackStatus.speaking &&
          next.status == TtsPlaybackStatus.idle &&
          next.segments.isNotEmpty;
      if (finished && hasNext && listEquals(next.segments, segments)) {
        context.pushReplacement(
          AppRoutes.bibleChapter(book, chapter + 1),
          extra: true,
        );
      }
    });
    if (widget.autoplay && !_autoplayDone && segments != null) {
      _autoplayDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted)
          ref.read(ttsNarrationControllerProvider.notifier).start(segments);
      });
    }

    return PremiumScaffold(
      title: '$book $chapter',
      body: SafeArea(
        child: MaxWidthCenter(
          child: Column(
            children: [
              Expanded(
                child: asyncPassage.when(
                  data: (passage) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final verse in passage.verses)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: HighlightableVerseText(
                              book: book,
                              chapter: chapter,
                              verse: verse,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          passage.translationName.isEmpty
                              ? 'Text from bible-api.com'
                              : passage.translationName,
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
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
              if (segments != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: TtsControlBar(segments: segments),
                ),
              _ChapterBar(
                book: book,
                chapter: chapter,
                count: _chapterCount,
                hasPrevious: hasPrevious,
                hasNext: hasNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Previous and next chapter either side of "Genesis 7 of 50"; tapping the
/// middle goes back to the book's chapter list.
class _ChapterBar extends StatelessWidget {
  const _ChapterBar({
    required this.book,
    required this.chapter,
    required this.count,
    required this.hasPrevious,
    required this.hasNext,
  });

  final String book;
  final int chapter;
  final int count;
  final bool hasPrevious;
  final bool hasNext;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Previous chapter',
              onPressed: hasPrevious
                  ? () => context.pushReplacement(
                      AppRoutes.bibleChapter(book, chapter - 1),
                    )
                  : null,
              icon: const Icon(LucideIcons.chevronLeft),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  '$book $chapter of $count',
                  style: text.titleSmall?.copyWith(color: scheme.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Next chapter',
              onPressed: hasNext
                  ? () => context.pushReplacement(
                      AppRoutes.bibleChapter(book, chapter + 1),
                    )
                  : null,
              icon: const Icon(LucideIcons.chevronRight),
            ),
          ],
        ),
      ),
    );
  }
}
