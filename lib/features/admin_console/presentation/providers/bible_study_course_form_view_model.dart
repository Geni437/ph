import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../bible_study/data/repositories/bible_study_repository_impl.dart';
import '../../../bible_study/domain/entities/bible_study_course.dart';
import 'admin_bible_study_provider.dart';

part 'bible_study_course_form_view_model.g.dart';

@riverpod
class BibleStudyCourseFormViewModel extends _$BibleStudyCourseFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Returns the newly created course on a successful create (`id ==
  /// null`) so the caller can navigate straight into it — `null` on
  /// update, or when `state` already carries the failure.
  Future<BibleStudyCourse?> save({
    required Map<String, dynamic> data,
    String? id,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(bibleStudyRepositoryProvider);
    if (id == null) {
      final result = await repository.createCourse(data);
      state = result.fold(
        (failure) => AsyncError(failure, StackTrace.current),
        (_) => const AsyncData(null),
      );
      if (result.isSuccess) ref.invalidate(adminBibleStudyCoursesProvider);
      return result.dataOrNull;
    }
    final result = await repository.updateCourse(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminBibleStudyCoursesProvider);
    return null;
  }
}
