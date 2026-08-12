import 'package:freezed_annotation/freezed_annotation.dart';

part 'prayer_wall_post.freezed.dart';

/// A public wall post — every viewer sees the same information
/// regardless of role; only the capability to delete differs, gated
/// client-side by whether the signed-in user is an admin (see
/// `PrayerWallPostTile`). `posterName` is null exactly when
/// `isAnonymous` is true — there is no `userId` field on this entity
/// at all, so nothing here could ever leak an anonymous poster's
/// identity even by accident, the same convention `AdminPrayerRequest`
/// established in Phase 7.
@freezed
sealed class PrayerWallPost with _$PrayerWallPost {
  const factory PrayerWallPost({
    required String id,
    required String message,
    required bool isAnonymous,
    required DateTime createdAt,
    required int prayingCount,
    String? posterName,
  }) = _PrayerWallPost;
}
