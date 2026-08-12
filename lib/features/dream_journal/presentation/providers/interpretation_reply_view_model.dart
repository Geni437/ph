import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/dream_journal_repository_impl.dart';
import 'shared_entries_for_review_provider.dart';

part 'interpretation_reply_view_model.g.dart';

/// An admin's reply action on one shared entry. Family-keyed by
/// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.
@riverpod
class InterpretationReplyViewModel extends _$InterpretationReplyViewModel {
  @override
  AsyncValue<void> build(String entryId) => const AsyncData(null);

  Future<void> submitReply(String reply) async {
    state = const AsyncLoading();
    final repliedBy = ref.read(currentUserIdProvider);
    final repository = ref.read(dreamJournalRepositoryProvider);
    final result = await repository.submitInterpretationReply(
      id: entryId,
      reply: reply,
      repliedBy: repliedBy,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(sharedEntriesForReviewProvider);
  }
}
