import '../../../../core/error/result.dart';
import '../entities/featured_sermon.dart';
import '../entities/service_time.dart';

/// Domain-owned contract for the Church Hub dashboard. One repository
/// rather than several, since every method is "read one Supabase table" —
/// there's no independent business logic per concept that would justify
/// splitting these into separate repositories.
abstract class ChurchHubRepository {
  Future<Result<List<ServiceTime>>> getServiceTimes();

  Future<Result<FeaturedSermon?>> getFeaturedSermon();

  /// Admin authoring — every service time regardless of active state,
  /// unlike [getServiceTimes].
  Future<Result<List<ServiceTime>>> getAllServiceTimes();

  Future<Result<void>> createServiceTime(Map<String, dynamic> data);

  Future<Result<void>> updateServiceTime(String id, Map<String, dynamic> data);

  Future<Result<void>> deleteServiceTime(String id);
}
