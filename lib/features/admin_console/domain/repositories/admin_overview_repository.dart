import '../../../../core/error/result.dart';

/// Dashboard-only aggregate counts — see
/// `AdminOverviewRemoteDataSource` for why this doesn't cover every
/// stat the Overview screen shows.
abstract class AdminOverviewRepository {
  Future<Result<int>> getTotalUserCount();

  Future<Result<int>> getNewUserCount(DateTime since);
}
