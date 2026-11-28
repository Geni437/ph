import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sermon.dart';
import '../../domain/entities/sermon_progress.dart';
import '../../domain/repositories/live_church_repository.dart';
import '../datasources/live_church_remote_datasource.dart';

part 'live_church_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class LiveChurchRepositoryImpl implements LiveChurchRepository {
  LiveChurchRepositoryImpl(this._dataSource);

  final LiveChurchRemoteDataSource? _dataSource;

  @override
  Future<Result<List<Sermon>>> getSermons() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getSermonRows();
      return Result.success(rows.map(_sermonFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Sermon>> getSermon(String sermonId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getSermonRow(sermonId);
      return Result.success(_sermonFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Category>>> getCategories() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getCategoryRows();
      return Result.success(rows.map(_categoryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<SermonProgress>>> getPlaybackHistory(
    String userId,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getPlaybackHistoryRows(userId);
      final progress = rows
          .where((row) => row['sermons'] != null)
          .map(_sermonProgressFromRow)
          .toList();
      return Result.success(progress);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> savePlaybackProgress({
    required String userId,
    required String sermonId,
    required int positionSeconds,
    int? durationSeconds,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.upsertPlaybackProgress(
        userId: userId,
        sermonId: sermonId,
        positionSeconds: positionSeconds,
        durationSeconds: durationSeconds,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Sermon>>> getBookmarkedSermons(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getBookmarkedSermonRows(userId);
      final sermons = rows
          .where((row) => row['sermons'] != null)
          .map((row) => _sermonFromRow(row['sermons'] as Map<String, dynamic>))
          .toList();
      return Result.success(sermons);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> addBookmark({
    required String userId,
    required String sermonId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertBookmark(userId: userId, sermonId: sermonId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> removeBookmark({
    required String userId,
    required String sermonId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteBookmark(userId: userId, sermonId: sermonId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> incrementViewCount(String sermonId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.incrementViewCount(sermonId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createSermon(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertSermon(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateSermon(
    String sermonId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateSermonRow(sermonId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteSermon(String sermonId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteSermonRow(sermonId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Sermon _sermonFromRow(Map<String, dynamic> row) {
    final category = row['categories'] as Map<String, dynamic>?;
    return Sermon(
      id: row['id'] as String,
      title: row['title'] as String,
      publishedAt: DateTime.parse(row['published_at'] as String),
      description: row['description'] as String?,
      speaker: row['speaker'] as String?,
      series: row['series'] as String?,
      categoryId: row['category_id'] as String?,
      categoryName: category?['name'] as String?,
      thumbnailUrl: row['thumbnail_url'] as String?,
      videoUrl: row['video_url'] as String?,
      hostedVideoUrl: row['hosted_video_url'] as String?,
      audioUrl: row['audio_url'] as String?,
      durationSeconds: row['duration_seconds'] as int?,
      isFeatured: row['is_featured'] as bool? ?? false,
      viewCount: row['view_count'] as int? ?? 0,
      isLiveRecording: row['is_live_recording'] as bool? ?? false,
    );
  }

  Category _categoryFromRow(Map<String, dynamic> row) {
    return Category(id: row['id'] as String, name: row['name'] as String);
  }

  SermonProgress _sermonProgressFromRow(Map<String, dynamic> row) {
    return SermonProgress(
      sermon: _sermonFromRow(row['sermons'] as Map<String, dynamic>),
      positionSeconds: row['position_seconds'] as int,
      durationSeconds: row['duration_seconds'] as int?,
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }
}

@riverpod
LiveChurchRepository liveChurchRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return LiveChurchRepositoryImpl(
    client == null ? null : LiveChurchRemoteDataSource(client),
  );
}
