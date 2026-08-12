import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon.dart';

part 'bookmarked_sermons_provider.g.dart';

@riverpod
Future<List<Sermon>> bookmarkedSermons(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getBookmarkedSermons(userId);
  return result.fold((failure) => throw failure, (data) => data);
}

/// Imperative add/remove, driving `BookmarkButton`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `LoginViewModel`.
@riverpod
class BookmarkToggle extends _$BookmarkToggle {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> toggle({
    required String sermonId,
    required bool isBookmarked,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(liveChurchRepositoryProvider);
    final result = isBookmarked
        ? await repository.removeBookmark(userId: userId, sermonId: sermonId)
        : await repository.addBookmark(userId: userId, sermonId: sermonId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref.invalidate(bookmarkedSermonsProvider);
  }
}
