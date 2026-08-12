import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/admin_dream_entry.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/dream_entry.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/dream_mood.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/dream_tag.dart';
import 'package:kingdom_platform/features/dream_journal/domain/repositories/dream_journal_repository.dart';

const DreamTag testDreamTag = DreamTag(id: 't1', name: 'Prophetic');

final DreamEntry testDreamEntry = DreamEntry(
  id: 'd1',
  title: 'Flying over the city',
  description: 'I was flying over the church building at night.',
  dreamDate: DateTime(2026, 8, 10),
  isShared: false,
  createdAt: DateTime(2026, 8, 10),
  mood: DreamMood.peaceful,
  tagId: testDreamTag.id,
  tagName: testDreamTag.name,
);

final AdminDreamEntry testAdminDreamEntry = AdminDreamEntry(
  id: 'd2',
  requesterName: 'Jane Doe',
  description: 'A recurring dream about a locked door.',
  dreamDate: DateTime(2026, 8, 9),
  createdAt: DateTime(2026, 8, 9),
  mood: DreamMood.confusing,
  tagName: 'Recurring',
);

/// Hand-written test double — same pattern as
/// `FakePrayerRequestsRepository`.
class FakeDreamJournalRepository implements DreamJournalRepository {
  FakeDreamJournalRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<DreamEntry> myEntriesToReturn = [testDreamEntry];
  List<AdminDreamEntry> sharedEntriesToReturn = [testAdminDreamEntry];
  int getSharedEntriesForReviewCallCount = 0;
  String? lastCreatedUserId;
  String? lastUpdatedId;
  String? lastDeletedId;
  ({String id, String reply, String repliedBy})? lastReplyArgs;

  @override
  Future<Result<List<DreamTag>>> getTags() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testDreamTag]);
  }

  @override
  Future<Result<List<DreamEntry>>> getMyEntries(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(myEntriesToReturn);
  }

  @override
  Future<Result<void>> createEntry({
    required String userId,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  }) async {
    lastCreatedUserId = userId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateEntry({
    required String id,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  }) async {
    lastUpdatedId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteEntry(String id) async {
    lastDeletedId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<AdminDreamEntry>>> getSharedEntriesForReview() async {
    getSharedEntriesForReviewCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(sharedEntriesToReturn);
  }

  @override
  Future<Result<void>> submitInterpretationReply({
    required String id,
    required String reply,
    required String repliedBy,
  }) async {
    lastReplyArgs = (id: id, reply: reply, repliedBy: repliedBy);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
