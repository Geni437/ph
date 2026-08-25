import 'package:freezed_annotation/freezed_annotation.dart';

import 'community_post.dart';

part 'community_comment.freezed.dart';

/// One reply on a Community Feed post, joined with the commenter's
/// profile. Same open-select/self-write/admin-moderate shape as
/// [CommunityPost].
@freezed
sealed class CommunityComment with _$CommunityComment {
  const factory CommunityComment({
    required String id,
    required String postId,
    required String authorId,
    required String authorName,
    required String body,
    required DateTime createdAt,
    String? authorAvatarUrl,
  }) = _CommunityComment;
}
