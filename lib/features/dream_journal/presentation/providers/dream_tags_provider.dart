import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/dream_journal_repository_impl.dart';
import '../../domain/entities/dream_tag.dart';

part 'dream_tags_provider.g.dart';

@riverpod
Future<List<DreamTag>> dreamTags(Ref ref) async {
  final repository = ref.watch(dreamJournalRepositoryProvider);
  final result = await repository.getTags();
  return result.fold((failure) => throw failure, (data) => data);
}
