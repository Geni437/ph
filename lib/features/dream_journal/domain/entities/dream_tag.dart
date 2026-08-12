import 'package:freezed_annotation/freezed_annotation.dart';

part 'dream_tag.freezed.dart';

/// The shared, admin-managed catalog of dream tags — same
/// authenticated-read/admin-write shape as `MinistryCategory`/
/// `EventCategory`/`GrowthHabit`.
@freezed
sealed class DreamTag with _$DreamTag {
  const factory DreamTag({required String id, required String name}) =
      _DreamTag;
}
