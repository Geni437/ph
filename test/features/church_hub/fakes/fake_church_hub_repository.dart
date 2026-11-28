import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/featured_sermon.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/service_time.dart';
import 'package:kingdom_platform/features/church_hub/domain/repositories/church_hub_repository.dart';

const ServiceTime testServiceTime = ServiceTime(
  id: 's1',
  label: 'Sunday Worship',
  dayOfWeek: 0,
  startTime: '09:00:00',
  location: 'Main Sanctuary',
);

/// Hand-written test double — lets each test decide success/failure per
/// method without a mocking framework, the same pattern used by
/// `FakeAuthRepository` in Phase 1. Trimmed to [ChurchHubRepository]'s
/// post-redesign surface (service times + featured sermon only).
class FakeChurchHubRepository implements ChurchHubRepository {
  FakeChurchHubRepository({this.failureToReturn});

  Failure? failureToReturn;
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedServiceTimeId;

  @override
  Future<Result<List<ServiceTime>>> getServiceTimes() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testServiceTime]);
  }

  @override
  Future<Result<FeaturedSermon?>> getFeaturedSermon() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<ServiceTime>>> getAllServiceTimes() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testServiceTime]);
  }

  @override
  Future<Result<void>> createServiceTime(Map<String, dynamic> data) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    lastSaveArgs = (id: null, data: data);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateServiceTime(
    String id,
    Map<String, dynamic> data,
  ) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    lastSaveArgs = (id: id, data: data);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteServiceTime(String id) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    lastDeletedServiceTimeId = id;
    return const Result.success(null);
  }
}
