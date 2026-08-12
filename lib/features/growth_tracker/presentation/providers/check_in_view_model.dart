import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/growth_tracker_repository_impl.dart';
import 'my_habit_log_dates_provider.dart';

part 'check_in_view_model.g.dart';

/// A member's check-in toggle for one habit. Family-keyed by `habitId`
/// — a list of habits must let one tile's toggle show a loading state
/// without freezing every other tile's toggle too, the same reasoning
/// `RsvpViewModel`/`MembershipViewModel` used.
@riverpod
class CheckInViewModel extends _$CheckInViewModel {
  @override
  AsyncValue<void> build(String habitId) => const AsyncData(null);

  Future<void> setCheckedIn({required bool checked}) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(growthTrackerRepositoryProvider);
    final result = await repository.setCheckedIn(
      userId: userId,
      habitId: habitId,
      date: DateTime.now(),
      checked: checked,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myHabitLogDatesProvider);
  }
}
