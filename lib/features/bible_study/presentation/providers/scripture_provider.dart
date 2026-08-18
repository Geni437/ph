import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/scripture_repository_impl.dart';
import '../../domain/entities/scripture_passage.dart';

part 'scripture_provider.g.dart';

@riverpod
Future<ScripturePassage> scripturePassage(Ref ref, String reference) async {
  final repository = ref.watch(scriptureRepositoryProvider);
  final result = await repository.getPassage(reference);
  return result.fold((failure) => throw failure, (data) => data);
}
