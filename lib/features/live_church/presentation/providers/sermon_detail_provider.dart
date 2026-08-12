import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon.dart';

part 'sermon_detail_provider.g.dart';

@riverpod
Future<Sermon> sermonDetail(Ref ref, String sermonId) async {
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getSermon(sermonId);
  return result.fold((failure) => throw failure, (data) => data);
}
