import 'package:freezed_annotation/freezed_annotation.dart';

import 'prayer_request.dart';

part 'admin_prayer_request.freezed.dart';

/// A request as the pastors see it: always with who asked, even when the
/// member asked anonymously (anonymous hides the name from other members only).
@freezed
sealed class AdminPrayerRequest with _$AdminPrayerRequest {
  const factory AdminPrayerRequest({
    required PrayerRequest request,
    String? askerName,
    String? askerPhone,
  }) = _AdminPrayerRequest;
}
