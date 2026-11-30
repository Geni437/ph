import '../../../../core/error/result.dart';
import '../entities/live_chat_message.dart';
import '../entities/service_note.dart';

/// Live chat and personal notes for a service (a `live_tv_segments` row).
abstract interface class LiveServiceRepository {
  /// The service's chat, oldest first, updated live as people post.
  Stream<List<LiveChatMessage>> watchChat(String segmentId);

  Future<Result<void>> sendChatMessage({required String segmentId, required String body});

  Future<Result<ServiceNote?>> getNoteForSegment({required String userId, required String segmentId});

  Future<Result<ServiceNote>> saveNoteForSegment({
    required String userId,
    required String segmentId,
    required String title,
    required DateTime? serviceDate,
    required String noteText,
  });

  Future<Result<List<ServiceNote>>> getMyNotes(String userId);

  Future<Result<void>> deleteNote(String noteId);
}
