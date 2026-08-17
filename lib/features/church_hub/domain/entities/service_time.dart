import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_time.freezed.dart';

/// [startTime] is the raw Postgres `time` string (e.g. `"09:00:00"`) —
/// formatting for display happens at the presentation layer so the domain
/// layer stays free of any Flutter/`intl` dependency.
@freezed
sealed class ServiceTime with _$ServiceTime {
  const factory ServiceTime({
    required String id,
    required String label,
    required int dayOfWeek,
    required String startTime,
    String? location,
    @Default(true) bool isActive,
    @Default(0) int sortOrder,
  }) = _ServiceTime;
}
