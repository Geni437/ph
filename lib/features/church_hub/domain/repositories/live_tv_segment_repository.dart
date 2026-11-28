import '../../../../core/error/result.dart';
import '../entities/live_tv_segment.dart';

abstract class LiveTvSegmentRepository {
  /// Live segment first, then archived ones newest-first.
  Future<Result<List<LiveTvSegment>>> getSegments();

  /// Archives whatever is currently live (only one can be at a time),
  /// then creates and starts a new one.
  Future<Result<void>> createAndGoLive({
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
  });

  Future<Result<void>> archiveSegment(String segmentId);

  Future<Result<void>> deleteSegment(String segmentId);
}
