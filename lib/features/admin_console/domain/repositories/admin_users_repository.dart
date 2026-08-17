import '../../../../core/error/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../entities/admin_user.dart';

abstract class AdminUsersRepository {
  Future<Result<List<AdminUser>>> getUsers();

  /// Writes straight to `profiles` (covered by the existing
  /// `profiles_update_admin` RLS policy) — no Edge Function needed for
  /// this, only the `auth.users` read requires the service-role key.
  Future<Result<void>> updateUserRole({
    required String userId,
    required UserRole role,
  });
}
