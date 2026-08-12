import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon_progress.dart';

part 'playback_history_provider.g.dart';

/// Newest-updated first. Both the "History" tab and the "Continue
/// Watching" row are derived views over this single fetch — see
/// [continueWatching] — rather than two separate queries.
@riverpod
Future<List<SermonProgress>> playbackHistory(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getPlaybackHistory(userId);
  return result.fold((failure) => throw failure, (data) => data);
}

/// The subset of [playbackHistory] that isn't finished yet, for the
/// dashboard's "Continue Watching" row.
@riverpod
Future<List<SermonProgress>> continueWatching(Ref ref) async {
  final history = await ref.watch(playbackHistoryProvider.future);
  return history.where((progress) => !progress.isFinished).toList();
}
