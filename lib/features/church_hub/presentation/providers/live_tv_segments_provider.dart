import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_tv_segment_repository_impl.dart';
import '../../domain/entities/live_tv_segment.dart';

part 'live_tv_segments_provider.g.dart';

/// Live segment first, then archived newest-first — shared by the admin
/// management screen and the member Watch Live screen's replay list.
@riverpod
Future<List<LiveTvSegment>> liveTvSegments(Ref ref) async {
  final repository = ref.watch(liveTvSegmentRepositoryProvider);
  final result = await repository.getSegments();
  return result.fold((failure) => throw failure, (data) => data);
}
