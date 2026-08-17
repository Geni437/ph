import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../bible_study/data/repositories/bible_study_repository_impl.dart';
import 'admin_bible_study_provider.dart';

part 'bible_study_course_delete_view_model.g.dart';

@riverpod
class BibleStudyCourseDeleteViewModel
    extends _$BibleStudyCourseDeleteViewModel {
  @override
  AsyncValue<void> build(String courseId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(bibleStudyRepositoryProvider);
    final result = await repository.deleteCourse(courseId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(adminBibleStudyCoursesProvider)
        ..invalidate(adminBibleStudyLessonsProvider);
    }
  }
}
