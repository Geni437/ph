import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/live_tv_program.dart';

part 'live_tv_programs_provider.g.dart';

@riverpod
Future<List<LiveTvProgram>> liveTvPrograms(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getLiveTvPrograms();
  return result.fold((failure) => throw failure, (data) => data);
}
