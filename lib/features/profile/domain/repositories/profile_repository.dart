import '../../../../core/error/result.dart';
import '../entities/profile.dart';

/// Domain-owned contract. The data layer supplies the concrete
/// implementation; presentation depends only on this abstraction.
abstract class ProfileRepository {
  Future<Result<Profile>> getProfile(String userId);
}
