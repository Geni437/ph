import 'package:freezed_annotation/freezed_annotation.dart';

part 'announcement.freezed.dart';

@freezed
sealed class Announcement with _$Announcement {
  const factory Announcement({
    required String id,
    required String title,
    required String body,
    required bool isPinned,
    required DateTime publishedAt,
    String? imageUrl,
    DateTime? expiresAt,
  }) = _Announcement;
}
