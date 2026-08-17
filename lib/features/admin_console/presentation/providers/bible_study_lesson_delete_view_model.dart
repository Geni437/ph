import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../bible_study/data/repositories/bible_study_repository_impl.dart';
import 'admin_bible_study_provider.dart';

part 'bible_study_lesson_delete_view_model.g.dart';

@riverpod
class BibleStudyLessonDeleteViewModel
    extends _$BibleStudyLessonDeleteViewModel {
  @override
  AsyncValue<void> build(String lessonId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(bibleStudyRepositoryProvider);
    final result = await repository.deleteLesson(lessonId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminBibleStudyLessonsProvider);
  }
}
