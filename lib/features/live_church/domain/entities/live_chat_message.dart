import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_chat_message.freezed.dart';

/// One message in a service's live chat (`live_chat_messages`). [authorName]
/// is the poster's display name at the time they posted, set by the server.
@freezed
sealed class LiveChatMessage with _$LiveChatMessage {
  const factory LiveChatMessage({
    required String id,
    required String segmentId,
    required String userId,
    required String authorName,
    required String body,
    required DateTime createdAt,
  }) = _LiveChatMessage;
}
