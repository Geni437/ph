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

  /// Everything beyond the role (edit details, set a password, suspend,
  /// reactivate, delete) goes through the admin-only `admin-manage-user`
  /// Edge Function, since it needs the service-role key.
  Future<Result<void>> manageUser(AdminUserAction action);
}

/// One account change made by an admin.
sealed class AdminUserAction {
  const AdminUserAction(this.userId);
  final String userId;
}

class EditUserDetails extends AdminUserAction {
  const EditUserDetails(super.userId, {this.displayName, this.email, this.phone});
  final String? displayName;
  final String? email;

  /// Empty clears it.
  final String? phone;
}

class SetUserPassword extends AdminUserAction {
  const SetUserPassword(super.userId, this.password);
  final String password;
}

class SuspendUser extends AdminUserAction {
  const SuspendUser(super.userId, {required this.suspend});
  final bool suspend;
}

class DeleteUser extends AdminUserAction {
  const DeleteUser(super.userId);
}
