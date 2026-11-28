import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/category.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/sermon.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/sermon_progress.dart';
import 'package:kingdom_platform/features/live_church/domain/repositories/live_church_repository.dart';

final Sermon testSermon = Sermon(
  id: 's1',
  title: 'Grace Abounds',
  publishedAt: DateTime(2026, 1, 4),
  speaker: 'Pastor John',
  series: 'Grace Series',
  categoryId: 'c1',
  categoryName: 'Sunday Service',
  audioUrl: 'https://example.com/grace-abounds.mp3',
  videoUrl: 'dQw4w9WgXcQ',
  durationSeconds: 2400,
);

final Sermon testPodcastSermon = Sermon(
  id: 's2',
  title: 'Midweek Devotional',
  publishedAt: DateTime(2026, 1, 7),
  speaker: 'Pastor Ada',
  audioUrl: 'https://example.com/midweek.mp3',
);

final Sermon testVideoOnlySermon = Sermon(
  id: 's3',
  title: 'Sunday Worship Set',
  publishedAt: DateTime(2026, 1, 11),
  videoUrl: 'oHg5SJYRHA0',
);

const Category testCategory = Category(id: 'c1', name: 'Sunday Service');

/// Hand-written test double — same pattern as `FakeChurchHubRepository`.
class FakeLiveChurchRepository implements LiveChurchRepository {
  FakeLiveChurchRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<Sermon>? sermonsToReturn;
  final List<String> bookmarkedSermonIds = [];
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedSermonId;
  final List<String> incrementedViewCountSermonIds = [];

  @override
  Future<Result<List<Sermon>>> getSermons() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      sermonsToReturn ?? [testSermon, testPodcastSermon, testVideoOnlySermon],
    );
  }

  @override
  Future<Result<Sermon>> getSermon(String sermonId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(testSermon);
  }

  @override
  Future<Result<List<Category>>> getCategories() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testCategory]);
  }

  @override
  Future<Result<List<SermonProgress>>> getPlaybackHistory(
    String userId,
  ) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([
      SermonProgress(
        sermon: testSermon,
        positionSeconds: 600,
        durationSeconds: 2400,
        updatedAt: DateTime(2026, 1, 5),
      ),
      SermonProgress(
        sermon: testPodcastSermon,
        positionSeconds: 300,
        durationSeconds: 300,
        updatedAt: DateTime(2026, 1, 6),
      ),
    ]);
  }

  @override
  Future<Result<void>> savePlaybackProgress({
    required String userId,
    required String sermonId,
    required int positionSeconds,
    int? durationSeconds,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<Sermon>>> getBookmarkedSermons(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      [testSermon, testPodcastSermon]
          .where((sermon) => bookmarkedSermonIds.contains(sermon.id))
          .toList(),
    );
  }

  @override
  Future<Result<void>> addBookmark({
    required String userId,
    required String sermonId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    bookmarkedSermonIds.add(sermonId);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> removeBookmark({
    required String userId,
    required String sermonId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    bookmarkedSermonIds.remove(sermonId);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> createSermon(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateSermon(
    String sermonId,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: sermonId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteSermon(String sermonId) async {
    lastDeletedSermonId = sermonId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> incrementViewCount(String sermonId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    incrementedViewCountSermonIds.add(sermonId);
    return const Result.success(null);
  }
}
