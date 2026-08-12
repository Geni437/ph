import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/dream_journal_repository_impl.dart';
import 'my_dream_entries_provider.dart';

part 'delete_entry_view_model.g.dart';

/// A member's delete action on one of their own entries. Family-keyed
/// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.
@riverpod
class DeleteEntryViewModel extends _$DeleteEntryViewModel {
  @override
  AsyncValue<void> build(String entryId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(dreamJournalRepositoryProvider);
    final result = await repository.deleteEntry(entryId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myDreamEntriesProvider);
  }
}
