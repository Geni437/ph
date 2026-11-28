import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/study_note.dart';
import '../providers/study_note_provider.dart';

/// Shared note editor — a bottom sheet listing existing notes (with
/// delete) plus a field to add a new one. Either [lessonId] (a
/// whole-devotion note) or [book]/[chapter]/[verse] (a verse note) must
/// be given, never both — matches how `StudyNote` itself is keyed.
class StudyNoteEditorSheet extends ConsumerStatefulWidget {
  const StudyNoteEditorSheet.forLesson({required this.lessonId, super.key})
    : book = null,
      chapter = null,
      verse = null;

  const StudyNoteEditorSheet.forVerse({
    required String this.book,
    required int this.chapter,
    required int this.verse,
    super.key,
  }) : lessonId = null;

  final String? lessonId;
  final String? book;
  final int? chapter;
  final int? verse;

  static Future<void> show(
    BuildContext context, {
    String? lessonId,
    String? book,
    int? chapter,
    int? verse,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: lessonId != null
            ? StudyNoteEditorSheet.forLesson(lessonId: lessonId)
            : StudyNoteEditorSheet.forVerse(
                book: book!,
                chapter: chapter!,
                verse: verse!,
              ),
      ),
    );
  }

  @override
  ConsumerState<StudyNoteEditorSheet> createState() =>
      _StudyNoteEditorSheetState();
}

class _StudyNoteEditorSheetState extends ConsumerState<StudyNoteEditorSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    final notifier = ref.read(studyNoteFormViewModelProvider.notifier);
    if (widget.lessonId != null) {
      await notifier.addLessonNote(lessonId: widget.lessonId!, noteText: text);
    } else {
      await notifier.addVerseNote(
        book: widget.book!,
        chapter: widget.chapter!,
        verse: widget.verse!,
        noteText: text,
      );
    }
    if (!mounted) return;
    final state = ref.read(studyNoteFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String message = error is Failure
          ? failureMessage(error)
          : 'Could not save your note. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncNotes = widget.lessonId != null
        ? ref.watch(notesForLessonProvider(widget.lessonId!))
        : ref.watch(notesForVerseProvider(widget.book!, widget.chapter!, widget.verse!));
    final bool isSaving = ref.watch(
      studyNoteFormViewModelProvider.select((s) => s.isLoading),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notes', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: asyncNotes.when(
                data: (notes) => notes.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Text(
                          'No notes yet.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: notes.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: AppSpacing.lg),
                        itemBuilder: (context, index) =>
                            _NoteTile(note: notes[index]),
                      ),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Text(
                  "Couldn't load notes.",
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumTextField(
              label: 'Add a note',
              controller: _controller,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumButton(
              label: 'Save Note',
              isLoading: isSaving,
              onPressed: isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteTile extends ConsumerWidget {
  const _NoteTile({required this.note});

  final StudyNote note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(note.noteText, style: Theme.of(context).textTheme.bodyMedium),
        ),
        IconButton(
          tooltip: 'Delete note',
          icon: Icon(Icons.delete_outline, color: scheme.error, size: 20),
          onPressed: () => ref
              .read(studyNoteFormViewModelProvider.notifier)
              .deleteNote(note),
        ),
      ],
    );
  }
}
