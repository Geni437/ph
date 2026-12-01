import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/highlight_color.dart';
import '../../domain/entities/scripture_passage.dart';
import '../../domain/entities/verse_highlight.dart';
import '../providers/verse_highlight_provider.dart';
import 'study_note_editor_sheet.dart';

/// One verse, rendered the same way `scripture_screen.dart` always has
/// (a superscript verse number + text), but tappable: a long-press opens
/// a 4-color swatch popover to highlight/underline it. Highlights are
/// keyed by normalized [book]/[chapter]/verse number, so the same verse
/// highlighted here and from the standalone Bible reader show the same
/// state.
class HighlightableVerseText extends ConsumerWidget {
  const HighlightableVerseText({
    required this.book,
    required this.chapter,
    required this.verse,
    super.key,
  });

  final String book;
  final int chapter;
  final ScriptureVerse verse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncHighlights = ref.watch(versesForChapterProvider(book, chapter));

    final HighlightColor? currentColor = asyncHighlights.maybeWhen(
      data: (highlights) => _colorFor(highlights, verse.number),
      orElse: () => null,
    );

    return GestureDetector(
      onLongPress: () => _showColorPopover(context, ref, currentColor),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: currentColor?.swatch.withValues(alpha: 0.45),
          borderRadius: AppRadii.smRadius,
        ),
        child: RichText(
          text: TextSpan(
            // Per design-handoff/DESIGN_SPEC.md §4 "Verse": body text
            // reads in the normal reading color — gold is reserved for
            // the superscript verse number only.
            style: textTheme.bodyLarge?.copyWith(height: 1.7, fontWeight: FontWeight.w400, fontSize: 19),
            children: [
              TextSpan(
                text: '${verse.number} ',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.superscripts()],
                ),
              ),
              TextSpan(text: verse.text),
            ],
          ),
        ),
      ),
    );
  }

  HighlightColor? _colorFor(List<VerseHighlight> highlights, int verseNumber) {
    for (final highlight in highlights) {
      if (highlight.verse == verseNumber) return highlight.color;
    }
    return null;
  }

  Future<void> _showColorPopover(
    BuildContext outerContext,
    WidgetRef ref,
    HighlightColor? currentColor,
  ) {
    return showModalBottomSheet<void>(
      context: outerContext,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final color in HighlightColor.values)
                    _ColorSwatchButton(
                      key: ValueKey('highlight-color-${color.raw}'),
                      color: color,
                      isSelected: color == currentColor,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          ref
                              .read(verseHighlightToggleProvider.notifier)
                              .setColor(
                                book: book,
                                chapter: chapter,
                                verse: verse.number,
                                currentColor: currentColor,
                                tappedColor: color,
                              ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(
                    StudyNoteEditorSheet.show(
                      outerContext,
                      book: book,
                      chapter: chapter,
                      verse: verse.number,
                    ),
                  );
                },
                icon: const Icon(Icons.edit_note),
                label: const Text('Note on this verse'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final HighlightColor color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.swatch,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? scheme.onSurface : Colors.transparent,
            width: 2,
          ),
        ),
        child: isSelected
            ? Icon(Icons.check, size: 18, color: scheme.onSurface)
            : null,
      ),
    );
  }
}
