import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_summary.freezed.dart';

@freezed
sealed class EventSummary with _$EventSummary {
  const factory EventSummary({
    required String id,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    String? location,
    String? imageUrl,
  }) = _EventSummary;
}
