import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/live_tv_segment.dart';
import '../../domain/repositories/live_tv_segment_repository.dart';
import '../datasources/live_tv_segment_remote_datasource.dart';

part 'live_tv_segment_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class LiveTvSegmentRepositoryImpl implements LiveTvSegmentRepository {
  LiveTvSegmentRepositoryImpl(this._dataSource);

  final LiveTvSegmentRemoteDataSource? _dataSource;

  @override
  Future<Result<List<LiveTvSegment>>> getSegments() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getSegmentRows();
      return Result.success(rows.map(_segmentFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createAndGoLive({
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.archiveAnyLiveSegments();
      await ds.insertLiveSegment({
        'title': title,
        'thumbnail_url': thumbnailUrl,
        'youtube_video_id': youtubeVideoId,
        'stream_url': streamUrl,
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> archiveSegment(String segmentId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.archiveSegmentRow(segmentId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteSegment(String segmentId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteSegmentRow(segmentId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  LiveTvSegment _segmentFromRow(Map<String, dynamic> row) {
    final String? startedAt = row['started_at'] as String?;
    final String? endedAt = row['ended_at'] as String?;
    return LiveTvSegment(
      id: row['id'] as String,
      isLive: row['is_live'] as bool? ?? false,
      title: row['title'] as String?,
      thumbnailUrl: row['thumbnail_url'] as String?,
      youtubeVideoId: row['youtube_video_id'] as String?,
      streamUrl: row['stream_url'] as String?,
      startedAt: startedAt == null ? null : DateTime.parse(startedAt),
      endedAt: endedAt == null ? null : DateTime.parse(endedAt),
    );
  }
}

@riverpod
LiveTvSegmentRepository liveTvSegmentRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return LiveTvSegmentRepositoryImpl(
    client == null ? null : LiveTvSegmentRemoteDataSource(client),
  );
}
