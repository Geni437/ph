import 'package:freezed_annotation/freezed_annotation.dart';

part 'growth_habit.freezed.dart';

/// The shared, admin-managed catalog of trackable disciplines — same
/// authenticated-read/admin-write shape as `MinistryCategory`/
/// `EventCategory`.
@freezed
sealed class GrowthHabit with _$GrowthHabit {
  const factory GrowthHabit({
    required String id,
    required String name,
    String? description,
  }) = _GrowthHabit;
}
