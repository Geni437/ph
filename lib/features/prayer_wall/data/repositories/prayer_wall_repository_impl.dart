import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/prayer_wall_post.dart';
import '../../domain/repositories/prayer_wall_repository.dart';
import '../datasources/prayer_wall_remote_datasource.dart';

part 'prayer_wall_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class PrayerWallRepositoryImpl implements PrayerWallRepository {
  PrayerWallRepositoryImpl(this._dataSource);

  final PrayerWallRemoteDataSource? _dataSource;

  @override
  Future<Result<List<PrayerWallPost>>> getWallPosts() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getWallPostRows();
      return Result.success(rows.map(_wallPostFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<bool>> getMyReaction({
    required String postId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getMyReactionRow(postId: postId, userId: userId);
      return Result.success(row != null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitPost({
    required String userId,
    required String message,
    required bool isAnonymous,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertWallPost(
        userId: userId,
        isAnonymous: isAnonymous,
        message: message,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> addReaction({
    required String postId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertReaction(postId: postId, userId: userId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deletePost(String postId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteWallPost(postId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  PrayerWallPost _wallPostFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    final reactions = row['prayer_wall_reactions'] as List<dynamic>;
    final int prayingCount = reactions.isEmpty
        ? 0
        : (reactions.first as Map<String, dynamic>)['count'] as int;
    return PrayerWallPost(
      id: row['id'] as String,
      message: row['message'] as String,
      isAnonymous: row['is_anonymous'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String),
      prayingCount: prayingCount,
      posterName: profile?['display_name'] as String?,
    );
  }
}

@riverpod
PrayerWallRepository prayerWallRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return PrayerWallRepositoryImpl(
    client == null ? null : PrayerWallRemoteDataSource(client),
  );
}
