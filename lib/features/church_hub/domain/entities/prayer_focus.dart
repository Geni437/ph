import 'package:freezed_annotation/freezed_annotation.dart';

part 'prayer_focus.freezed.dart';

@freezed
sealed class PrayerFocus with _$PrayerFocus {
  const factory PrayerFocus({
    required String id,
    required DateTime weekStart,
    required String title,
    required String body,
  }) = _PrayerFocus;
}
