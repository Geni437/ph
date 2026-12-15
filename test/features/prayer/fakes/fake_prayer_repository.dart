import 'dart:async';

import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/admin_prayer_request.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_request.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_wall_post.dart';
import 'package:kingdom_platform/features/prayer/domain/repositories/prayer_repository.dart';

/// Records every call as a short string and answers with what a test set.
class FakePrayerRepository implements PrayerRepository {
  final List<String> calls = [];
  List<PrayerRequest> mine = [];
  List<PrayerWallPost> wallPosts = [];
  List<AdminPrayerRequest> all = [];

  /// Returned by [withdraw] instead of success when set.
  Failure? withdrawFailure;

  /// When set, [setPrayed] waits for it (to test taps while saving).
  Completer<void>? prayedGate;

  @override
  Future<Result<void>> ask({
    required String userId,
    required String message,
    required bool isAnonymous,
    required bool shareOnWall,
  }) async {
    calls.add('ask:$message:anon=$isAnonymous:wall=$shareOnWall');
    mine = [PrayerRequest(id: 'new', message: message.trim(), createdAt: DateTime.now()), ...mine];
    return const Result.success(null);
  }

  @override
  Future<Result<List<PrayerRequest>>> myRequests(String userId) async => Result.success(mine);

  @override
  Future<Result<void>> withdraw(String id) async {
    calls.add('withdraw:$id');
    final Failure? failure = withdrawFailure;
    return failure == null ? const Result.success(null) : Result.failure(failure);
  }

  @override
  Future<Result<List<PrayerWallPost>>> wall({int limit = 30, DateTime? before}) async =>
      Result.success(before == null ? wallPosts : const []);

  @override
  Future<Result<void>> setPrayed(String requestId, String userId, {required bool prayed}) async {
    calls.add('prayed:$requestId:$prayed');
    await prayedGate?.future;
    return const Result.success(null);
  }

  @override
  Future<Result<List<AdminPrayerRequest>>> allRequests() async => Result.success(all);

  @override
  Future<Result<void>> reply(String id, String reply, String adminId) async {
    calls.add('reply:$id:$reply');
    return const Result.success(null);
  }

  @override
  Future<Result<void>> setStatus(String id, PrayerStatus status) async {
    calls.add('status:$id:${status.name}');
    return const Result.success(null);
  }

  @override
  Future<Result<void>> setWallHidden(String id, {required bool hidden}) async {
    calls.add('hidden:$id:$hidden');
    return const Result.success(null);
  }
}
