import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/domain/repositories/admin_overview_repository.dart';

/// Hand-written test double — same pattern as `FakeMinistriesRepository`.
class FakeAdminOverviewRepository implements AdminOverviewRepository {
  FakeAdminOverviewRepository({this.failureToReturn});

  Failure? failureToReturn;
  int totalUserCountToReturn = 0;
  int newUserCountToReturn = 0;
  DateTime? lastNewUserCountSince;

  @override
  Future<Result<int>> getTotalUserCount() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(totalUserCountToReturn);
  }

  @override
  Future<Result<int>> getNewUserCount(DateTime since) async {
    lastNewUserCountSince = since;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(newUserCountToReturn);
  }
}
