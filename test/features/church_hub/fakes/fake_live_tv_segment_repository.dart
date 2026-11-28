import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/live_tv_segment.dart';
import 'package:kingdom_platform/features/church_hub/domain/repositories/live_tv_segment_repository.dart';

const LiveTvSegment testLiveSegment = LiveTvSegment(
  id: 'seg-live',
  isLive: true,
  title: 'Sunday Service',
  youtubeVideoId: 'abc123',
);

const LiveTvSegment testArchivedSegment = LiveTvSegment(
  id: 'seg-archived',
  isLive: false,
  title: 'Midweek Prayer',
  youtubeVideoId: 'def456',
);

/// Hand-written test double, same pattern as `FakeChurchHubRepository`.
class FakeLiveTvSegmentRepository implements LiveTvSegmentRepository {
  FakeLiveTvSegmentRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<LiveTvSegment> segmentsToReturn = [testLiveSegment, testArchivedSegment];
  ({String? title, String? thumbnailUrl, String? youtubeVideoId, String? streamUrl})?
  lastGoLiveArgs;
  String? lastArchivedSegmentId;
  String? lastDeletedSegmentId;

  @override
  Future<Result<List<LiveTvSegment>>> getSegments() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(segmentsToReturn);
  }

  @override
  Future<Result<void>> createAndGoLive({
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
  }) async {
    lastGoLiveArgs = (
      title: title,
      thumbnailUrl: thumbnailUrl,
      youtubeVideoId: youtubeVideoId,
      streamUrl: streamUrl,
    );
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> archiveSegment(String segmentId) async {
    lastArchivedSegmentId = segmentId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteSegment(String segmentId) async {
    lastDeletedSegmentId = segmentId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
