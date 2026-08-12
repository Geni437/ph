import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon.dart';

part 'sermons_provider.g.dart';

@riverpod
Future<List<Sermon>> sermons(Ref ref) async {
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getSermons();
  return result.fold((failure) => throw failure, (data) => data);
}
