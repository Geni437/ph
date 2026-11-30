import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_service_repository_impl.dart';
import '../../domain/entities/live_chat_message.dart';
import '../../domain/entities/service_note.dart';

part 'live_service_providers.g.dart';

/// The signed-in member's id, or null for a guest. Guests can read the chat;
/// posting and notes need an account.
@riverpod
String? signedInUserId(Ref ref) {
  final AuthStatus? status = ref.watch(authStateChangesProvider).value;
  return switch (status) {
    AuthStatusAuthenticated(:final user) => user.id,
    _ => null,
  };
}

/// A service's live chat, oldest first, updated as people post.
@riverpod
Stream<List<LiveChatMessage>> liveChat(Ref ref, String segmentId) {
  return ref.watch(liveServiceRepositoryProvider).watchChat(segmentId);
}

/// The signed-in member's note for one service, or null if they haven't
/// written one yet.
@riverpod
Future<ServiceNote?> serviceNoteForSegment(Ref ref, String segmentId) async {
  final String? userId = ref.watch(signedInUserIdProvider);
  if (userId == null) return null;
  final result = await ref.watch(liveServiceRepositoryProvider).getNoteForSegment(userId: userId, segmentId: segmentId);
  return result.fold((failure) => throw failure, (data) => data);
}

/// Every service note the signed-in member has written, newest first.
@riverpod
Future<List<ServiceNote>> myServiceNotes(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final result = await ref.watch(liveServiceRepositoryProvider).getMyNotes(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
