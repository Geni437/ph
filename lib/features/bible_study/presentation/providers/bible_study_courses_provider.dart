import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/bible_study_repository_impl.dart';
import '../../domain/entities/bible_study_course.dart';

part 'bible_study_courses_provider.g.dart';

@riverpod
Future<List<BibleStudyCourse>> bibleStudyCourses(Ref ref) async {
  final repository = ref.watch(bibleStudyRepositoryProvider);
  final result = await repository.getCourses();
  return result.fold((failure) => throw failure, (data) => data);
}
