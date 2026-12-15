import 'package:freezed_annotation/freezed_annotation.dart';

import 'prayer_request.dart';

part 'prayer_wall_post.freezed.dart';

/// A request shared on the community prayer wall. [displayName] is null when
/// the member asked anonymously.
@freezed
sealed class PrayerWallPost with _$PrayerWallPost {
  const factory PrayerWallPost({
    required String id,
    required String message,
    required DateTime createdAt,
    @Default(PrayerStatus.pending) PrayerStatus status,
    String? displayName,
    @Default(0) int prayedCount,
    @Default(false) bool iPrayed,
    @Default(false) bool isMine,
  }) = _PrayerWallPost;
}
