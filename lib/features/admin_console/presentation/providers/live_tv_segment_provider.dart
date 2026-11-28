import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/live_tv_segment_repository_impl.dart';
import '../../../church_hub/presentation/providers/live_tv_segments_provider.dart';

part 'live_tv_segment_provider.g.dart';

/// Imperative go-live/archive/delete, driving the admin screen. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.
@riverpod
class LiveTvSegmentActionViewModel extends _$LiveTvSegmentActionViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> goLive({
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(liveTvSegmentRepositoryProvider);
    final result = await repository.createAndGoLive(
      title: title,
      thumbnailUrl: thumbnailUrl,
      youtubeVideoId: youtubeVideoId,
      streamUrl: streamUrl,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref.invalidate(liveTvSegmentsProvider);
  }

  Future<void> archive(String segmentId) async {
    state = const AsyncLoading();
    final repository = ref.read(liveTvSegmentRepositoryProvider);
    final result = await repository.archiveSegment(segmentId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref.invalidate(liveTvSegmentsProvider);
  }

  Future<void> delete(String segmentId) async {
    state = const AsyncLoading();
    final repository = ref.read(liveTvSegmentRepositoryProvider);
    final result = await repository.deleteSegment(segmentId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref.invalidate(liveTvSegmentsProvider);
  }
}
