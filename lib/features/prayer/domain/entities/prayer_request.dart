import 'package:freezed_annotation/freezed_annotation.dart';

part 'prayer_request.freezed.dart';

/// Where a prayer request stands. Members see "Pending" until the pastors
/// mark it answered.
enum PrayerStatus {
  pending('Pending'),
  answered('Answered')
  ;

  const PrayerStatus(this.label);

  final String label;

  static PrayerStatus fromDb(String? value) => value == 'answered' ? answered : pending;
}

/// One member's prayer request, as the member (or a pastor) sees it.
@freezed
sealed class PrayerRequest with _$PrayerRequest {
  const factory PrayerRequest({
    required String id,
    required String message,
    required DateTime createdAt,
    @Default(false) bool isAnonymous,
    @Default(false) bool shareOnWall,
    @Default(false) bool wallHidden,
    @Default(PrayerStatus.pending) PrayerStatus status,
    String? adminReply,
    DateTime? repliedAt,
    DateTime? answeredAt,
    @Default(0) int prayedCount,
  }) = _PrayerRequest;
}
