import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/prayer_repository_impl.dart';
import '../../domain/entities/admin_prayer_request.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_wall_post.dart';

part 'prayer_providers.g.dart';

T _unwrap<T>(Result<T> result) => switch (result) {
  Success<T>(:final data) => data,
  ResultFailure<T>(:final failure) => throw failure,
};

/// The signed-in member's requests, newest first; empty when signed out.
@riverpod
Future<List<PrayerRequest>> myPrayerRequests(Ref ref) async {
  final String? userId = ref.watch(signedInUserIdProvider);
  if (userId == null) return const [];
  return _unwrap(await ref.watch(prayerRepositoryProvider).myRequests(userId));
}

/// Every request with who asked — the admin Prayer page.
@riverpod
Future<List<AdminPrayerRequest>> adminPrayerRequests(Ref ref) async =>
    _unwrap(await ref.watch(prayerRepositoryProvider).allRequests());

/// The community prayer wall: newest first, more pages on demand, and
/// "I prayed" applied straight away (undone if saving fails).
@riverpod
class PrayerWall extends _$PrayerWall {
  static const int pageSize = 30;

  final Set<String> _saving = {};
  bool _loadingMore = false;

  /// False once a page came back short: there's nothing older.
  bool hasMore = true;

  @override
  Future<List<PrayerWallPost>> build() async {
    hasMore = true;
    final String? userId = ref.watch(signedInUserIdProvider);
    if (userId == null) return const [];
    final List<PrayerWallPost> posts = _unwrap(await ref.watch(prayerRepositoryProvider).wall(limit: pageSize));
    hasMore = posts.length == pageSize;
    return posts;
  }

  Future<void> loadMore() async {
    final List<PrayerWallPost>? current = state.value;
    if (current == null || current.isEmpty || !hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final Result<List<PrayerWallPost>> page = await ref
          .read(prayerRepositoryProvider)
          .wall(limit: pageSize, before: current.last.createdAt);
      final List<PrayerWallPost>? older = page.dataOrNull;
      if (older == null) return;
      hasMore = older.length == pageSize;
      state = AsyncData([...current, ...older]);
    } finally {
      _loadingMore = false;
    }
  }

  /// Flips "I prayed" for [post]. Returns the failure when it couldn't be
  /// saved (the post is put back as it was); taps while saving are ignored.
  Future<Failure?> togglePrayed(PrayerWallPost post) async {
    final String? userId = ref.read(signedInUserIdProvider);
    if (userId == null || !_saving.add(post.id)) return null;
    final bool prayed = !post.iPrayed;
    _replace(post.copyWith(iPrayed: prayed, prayedCount: post.prayedCount + (prayed ? 1 : -1)));
    try {
      final Result<void> result = await ref.read(prayerRepositoryProvider).setPrayed(post.id, userId, prayed: prayed);
      final Failure? failure = result.failureOrNull;
      if (failure != null) _replace(post);
      return failure;
    } finally {
      _saving.remove(post.id);
    }
  }

  void _replace(PrayerWallPost post) {
    final List<PrayerWallPost>? current = state.value;
    if (current == null) return;
    state = AsyncData([for (final p in current) p.id == post.id ? post : p]);
  }
}
