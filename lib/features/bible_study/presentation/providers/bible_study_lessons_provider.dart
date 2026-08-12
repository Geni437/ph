import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/bible_study_repository_impl.dart';
import '../../domain/entities/bible_study_lesson.dart';

part 'bible_study_lessons_provider.g.dart';

/// Every lesson across every course, in one fetch — the course-lessons
/// screen and the lesson-detail screen both just filter/find within
/// this same already-fetched list, no second query.
@riverpod
Future<List<BibleStudyLesson>> bibleStudyLessons(Ref ref) async {
  final repository = ref.watch(bibleStudyRepositoryProvider);
  final result = await repository.getLessons();
  return result.fold((failure) => throw failure, (data) => data);
}
