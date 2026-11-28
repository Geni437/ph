import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/scripture_repository_impl.dart';
import '../../domain/entities/scripture_passage.dart';

part 'bible_reader_provider.g.dart';

@riverpod
Future<ScripturePassage> bibleChapter(Ref ref, String book, int chapter) async {
  final repository = ref.watch(scriptureRepositoryProvider);
  final result = await repository.getChapter(book, chapter);
  return result.fold((failure) => throw failure, (data) => data);
}
