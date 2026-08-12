import 'package:freezed_annotation/freezed_annotation.dart';

part 'testimony.freezed.dart';

/// A member's own testimony — full view, since the member always sees
/// everything they wrote regardless of `isPublic`/`isApproved`. Editing
/// this record always resets `isApproved` to false server-side (see
/// `TestimonyTrackerRepository.updateTestimony`), so a member seeing
/// `isApproved: true` here is always in sync with the public feed.
@freezed
sealed class Testimony with _$Testimony {
  const factory Testimony({
    required String id,
    required String description,
    required bool isPublic,
    required bool isApproved,
    required DateTime createdAt,
    String? title,
  }) = _Testimony;
}
