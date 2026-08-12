import 'package:freezed_annotation/freezed_annotation.dart';

part 'event.freezed.dart';

@freezed
sealed class Event with _$Event {
  const factory Event({
    required String id,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    String? description,
    String? location,
    String? imageUrl,
    String? categoryId,
    String? categoryName,
  }) = _Event;
}
