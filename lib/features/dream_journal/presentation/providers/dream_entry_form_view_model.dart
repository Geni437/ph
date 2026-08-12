import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/dream_journal_repository_impl.dart';
import '../../domain/entities/dream_mood.dart';
import 'my_dream_entries_provider.dart';

part 'dream_entry_form_view_model.g.dart';

/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// since only one compose/edit form exists on screen at a time, the
/// same reasoning `SubmitPrayerRequestViewModel` used.
@riverpod
class DreamEntryFormViewModel extends _$DreamEntryFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Only whether [id] is passed decides which repository method runs.
  Future<void> save({
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? id,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(dreamJournalRepositoryProvider);
    final result = id == null
        ? await repository.createEntry(
            userId: ref.read(currentUserIdProvider),
            title: title,
            description: description,
            dreamDate: dreamDate,
            mood: mood,
            interpretationNotes: interpretationNotes,
            tagId: tagId,
            isShared: isShared,
          )
        : await repository.updateEntry(
            id: id,
            title: title,
            description: description,
            dreamDate: dreamDate,
            mood: mood,
            interpretationNotes: interpretationNotes,
            tagId: tagId,
            isShared: isShared,
          );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myDreamEntriesProvider);
  }
}
