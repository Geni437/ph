import 'package:freezed_annotation/freezed_annotation.dart';

part 'ministry.freezed.dart';

@freezed
sealed class Ministry with _$Ministry {
  const factory Ministry({
    required String id,
    required String name,
    String? description,
    String? meetingSchedule,
    String? location,
    String? imageUrl,
    String? categoryId,
    String? categoryName,
    String? leaderId,
    String? leaderName,
  }) = _Ministry;
}
