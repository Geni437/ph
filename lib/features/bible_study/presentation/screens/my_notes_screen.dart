import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/study_note.dart';
import '../providers/study_note_provider.dart';

/// Every note the member has taken — from Bible Study's devotional/
/// Scripture steps or the standalone Bible reader — newest first, so
/// notes taken along the way are actually reviewable later.
class MyNotesScreen extends ConsumerWidget {
  const MyNotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNotes = ref.watch(myStudyNotesProvider);

    return PremiumScaffold(
      title: 'My Notes',
      body: asyncNotes.when(
        data: (notes) {
          if (notes.isEmpty) {
            return const _EmptyState(message: "You haven't saved any notes yet.");
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: notes.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => _NoteCard(note: notes[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load your notes.",
          onRetry: () => ref.invalidate(myStudyNotesProvider),
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final StudyNote note;

  String get _label {
    if (note.book != null && note.chapter != null && note.verse != null) {
      return '${note.book} ${note.chapter}:${note.verse}';
    }
    return 'Devotional note';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _label,
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete note',
                icon: Icon(Icons.delete_outline, color: scheme.error, size: 20),
                onPressed: () => ref
                    .read(studyNoteFormViewModelProvider.notifier)
                    .deleteNote(note),
              ),
            ],
          ),
          Text(note.noteText, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
