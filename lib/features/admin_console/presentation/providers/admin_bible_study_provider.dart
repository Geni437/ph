import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../bible_study/data/repositories/bible_study_repository_impl.dart';
import '../../../bible_study/domain/entities/bible_study_course.dart';
import '../../../bible_study/domain/entities/bible_study_lesson.dart';

part 'admin_bible_study_provider.g.dart';

/// `BibleStudyRepository.getCourses()`/`getLessons()` already fetch every
/// row with no filtering, so the admin screens reuse them directly —
/// these providers exist as their own invalidation targets, kept
/// separate from the member-facing `bibleStudyCoursesProvider`/
/// `bibleStudyLessonsProvider`.
@riverpod
Future<List<BibleStudyCourse>> adminBibleStudyCourses(Ref ref) async {
  final repository = ref.watch(bibleStudyRepositoryProvider);
  final result = await repository.getCourses();
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<BibleStudyLesson>> adminBibleStudyLessons(Ref ref) async {
  final repository = ref.watch(bibleStudyRepositoryProvider);
  final result = await repository.getLessons();
  return result.fold((failure) => throw failure, (data) => data);
}
