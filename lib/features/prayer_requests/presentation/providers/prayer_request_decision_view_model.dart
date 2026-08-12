import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/prayer_requests_repository_impl.dart';
import '../../domain/entities/prayer_request_status.dart';
import 'prayer_requests_for_review_provider.dart';

part 'prayer_request_decision_view_model.g.dart';

/// An admin's status-change/reply action on one request. Family-keyed
/// by request `id` — a review list must let one row's action show a
/// loading state without freezing every other row's actions too, the
/// same reasoning `MembershipDecisionViewModel` used in Phase 6.
@riverpod
class PrayerRequestDecisionViewModel extends _$PrayerRequestDecisionViewModel {
  @override
  AsyncValue<void> build(String id) => const AsyncData(null);

  Future<void> setStatus(PrayerRequestStatus status) async {
    state = const AsyncLoading();
    final repository = ref.read(prayerRequestsRepositoryProvider);
    final result = await repository.updateStatus(id: id, status: status);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(prayerRequestsForReviewProvider);
  }

  Future<void> submitReply(String reply) async {
    state = const AsyncLoading();
    final repliedBy = ref.read(currentUserIdProvider);
    final repository = ref.read(prayerRequestsRepositoryProvider);
    final result = await repository.submitReply(
      id: id,
      reply: reply,
      repliedBy: repliedBy,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(prayerRequestsForReviewProvider);
  }
}
