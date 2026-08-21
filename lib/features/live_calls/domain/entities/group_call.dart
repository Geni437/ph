import 'package:freezed_annotation/freezed_annotation.dart';

import 'call_lifecycle_stage.dart';

part 'group_call.freezed.dart';

enum GroupCallStatus {
  scheduled,
  cancelled;

  static GroupCallStatus fromRaw(String raw) => switch (raw) {
    'cancelled' => GroupCallStatus.cancelled,
    _ => GroupCallStatus.scheduled,
  };

  String get raw => switch (this) {
    GroupCallStatus.scheduled => 'scheduled',
    GroupCallStatus.cancelled => 'cancelled',
  };
}

/// An admin-hosted group video session. Readable by every authenticated
/// member (they need to browse and request/join) — RLS grants open select,
/// only mutation is admin-only.
@freezed
sealed class GroupCall with _$GroupCall {
  const factory GroupCall({
    required String id,
    required String title,
    required String createdBy,
    required DateTime scheduledTime,
    required bool isOpen,
    required GroupCallStatus status,
    String? description,
    int? maxParticipants,
    DateTime? callStartedAt,
    DateTime? callEndedAt,
  }) = _GroupCall;
}

extension GroupCallX on GroupCall {
  CallLifecycleStage get stage {
    if (status == GroupCallStatus.cancelled) return CallLifecycleStage.cancelled;
    if (callEndedAt != null) return CallLifecycleStage.completed;
    if (callStartedAt != null) return CallLifecycleStage.active;
    return CallLifecycleStage.upcoming;
  }

  bool get isStartingSoon =>
      stage == CallLifecycleStage.upcoming && isWithinStartingSoonWindow(scheduledTime);

  bool get canJoinDirectly => stage != CallLifecycleStage.cancelled && callEndedAt == null;
}
