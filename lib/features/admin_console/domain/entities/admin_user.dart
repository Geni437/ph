import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../profile/domain/entities/profile.dart';

part 'admin_user.freezed.dart';

/// One member as seen by the admin Users screen — `auth.users` fields
/// (`email`, `createdAt`, `lastSignInAt`) joined with their `profiles`
/// row, assembled server-side by the `admin-list-users` Edge Function
/// since `auth.users` is invisible to a normal RLS-scoped client query.
@freezed
sealed class AdminUser with _$AdminUser {
  const factory AdminUser({
    required String id,
    required DateTime createdAt,
    required UserRole role,
    String? email,
    DateTime? lastSignInAt,
    String? displayName,
    String? avatarUrl,
    String? phone,
    @Default(false) bool suspended,
  }) = _AdminUser;
}
