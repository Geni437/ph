import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../bible_study/data/repositories/bible_study_repository_impl.dart';
import 'admin_bible_study_provider.dart';

part 'bible_study_lesson_form_view_model.g.dart';

@riverpod
class BibleStudyLessonFormViewModel extends _$BibleStudyLessonFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(bibleStudyRepositoryProvider);
    final result = id == null
        ? await repository.createLesson(data)
        : await repository.updateLesson(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminBibleStudyLessonsProvider);
  }
}
