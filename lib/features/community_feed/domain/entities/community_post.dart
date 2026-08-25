import 'package:freezed_annotation/freezed_annotation.dart';

part 'community_post.freezed.dart';

/// One post in the Community Feed, joined with the author's profile and
/// live like/comment counts. Readable by every authenticated member —
/// RLS grants open select; only a post's own author (or an admin,
/// moderating) may delete it.
@freezed
sealed class CommunityPost with _$CommunityPost {
  const factory CommunityPost({
    required String id,
    required String authorId,
    required String authorName,
    required DateTime createdAt,
    required int likeCount,
    required int commentCount,
    String? authorAvatarUrl,
    String? body,
    String? imageUrl,
  }) = _CommunityPost;
}
