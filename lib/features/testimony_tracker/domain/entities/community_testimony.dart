import 'package:freezed_annotation/freezed_annotation.dart';

part 'community_testimony.freezed.dart';

/// A testimony as seen by someone other than its author — used for
/// both the public feed (always approved, guaranteed by RLS) and the
/// admin review queue (pending and approved alike, distinguished by
/// [isApproved]). One shared entity since both callers get the same
/// row shape; only the RLS-filtered result set differs — unlike
/// `DreamEntry`/`AdminDreamEntry`, which needed two entities because
/// their two viewers needed genuinely different fields.
@freezed
sealed class CommunityTestimony with _$CommunityTestimony {
  const factory CommunityTestimony({
    required String id,
    required String posterName,
    required String description,
    required bool isApproved,
    required DateTime createdAt,
    String? title,
  }) = _CommunityTestimony;
}
