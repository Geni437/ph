import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/bible_study_repository_impl.dart';
import 'my_completed_lesson_ids_provider.dart';

part 'lesson_completion_view_model.g.dart';

/// A member's completion toggle for one lesson. Family-keyed by
/// `lessonId` — a list of lessons must let one tile's toggle show a
/// loading state without freezing every other tile's toggle too, the
/// same reasoning `CheckInViewModel` used.
@riverpod
class LessonCompletionViewModel extends _$LessonCompletionViewModel {
  @override
  AsyncValue<void> build(String lessonId) => const AsyncData(null);

  Future<void> setCompleted({required bool completed}) async {
    state = const AsyncLoading();
    final String userId;
    try {
      userId = ref.read(currentUserIdProvider);
    } on Object catch (error, stackTrace) {
      // Not signed in (a guest, or a sign-in that has lapsed): nothing to
      // save against. Must still leave the loading state, or the caller's
      // button spins forever.
      state = AsyncError(error, stackTrace);
      return;
    }
    final repository = ref.read(bibleStudyRepositoryProvider);
    final result = await repository.setLessonCompleted(
      userId: userId,
      lessonId: lessonId,
      completed: completed,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myCompletedLessonIdsProvider);
  }
}
