import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/bible_study_repository_impl.dart';

part 'my_completed_lesson_ids_provider.g.dart';

@riverpod
Future<Set<String>> myCompletedLessonIds(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(bibleStudyRepositoryProvider);
  final result = await repository.getMyCompletedLessonIds(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
