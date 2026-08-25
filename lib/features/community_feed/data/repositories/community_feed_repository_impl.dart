import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/community_comment.dart';
import '../../domain/entities/community_post.dart';
import '../../domain/repositories/community_feed_repository.dart';
import '../datasources/community_feed_remote_datasource.dart';

part 'community_feed_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class CommunityFeedRepositoryImpl implements CommunityFeedRepository {
  CommunityFeedRepositoryImpl(this._dataSource);

  final CommunityFeedRemoteDataSource? _dataSource;

  @override
  Future<Result<List<CommunityPost>>> getFeedPosts() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getFeedPostRows();
      return Result.success(rows.map(_postFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createPost({
    required String authorId,
    String? body,
    String? imageUrl,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertPost({
        'author_id': authorId,
        if (body != null) 'body': body,
        if (imageUrl != null) 'image_url': imageUrl,
      });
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
      await ds.deletePostRow(postId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<bool>> getMyLike({
    required String postId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getMyLikeRow(postId: postId, userId: userId);
      return Result.success(row != null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> likePost({
    required String postId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertLike(postId: postId, userId: userId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> unlikePost({
    required String postId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteLike(postId: postId, userId: userId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<CommunityComment>>> getComments(String postId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getCommentRows(postId);
      return Result.success(rows.map(_commentFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> addComment({
    required String postId,
    required String authorId,
    required String body,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertComment({
        'post_id': postId,
        'author_id': authorId,
        'body': body,
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteComment(String commentId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteCommentRow(commentId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  int _countFrom(Map<String, dynamic> row, String key) {
    final list = row[key] as List<dynamic>;
    if (list.isEmpty) return 0;
    return (list.first as Map<String, dynamic>)['count'] as int;
  }

  CommunityPost _postFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    return CommunityPost(
      id: row['id'] as String,
      authorId: row['author_id'] as String,
      authorName: profile?['display_name'] as String? ?? 'Member',
      authorAvatarUrl: profile?['avatar_url'] as String?,
      body: row['body'] as String?,
      imageUrl: row['image_url'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      likeCount: _countFrom(row, 'community_post_likes'),
      commentCount: _countFrom(row, 'community_post_comments'),
    );
  }

  CommunityComment _commentFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    return CommunityComment(
      id: row['id'] as String,
      postId: row['post_id'] as String,
      authorId: row['author_id'] as String,
      authorName: profile?['display_name'] as String? ?? 'Member',
      authorAvatarUrl: profile?['avatar_url'] as String?,
      body: row['body'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

@riverpod
CommunityFeedRepository communityFeedRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return CommunityFeedRepositoryImpl(
    client == null ? null : CommunityFeedRemoteDataSource(client),
  );
}
