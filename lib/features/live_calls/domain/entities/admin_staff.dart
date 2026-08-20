import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_staff.freezed.dart';

/// A pastor/minister/counsellor — in practice just any `profiles` row
/// with `role = 'admin'`, made readable to members by the
/// `profiles_select_admin_staff` policy since there's no separate staff
/// role/tag in this schema. Powers the "which admin" picker on the
/// request-a-call form and the admin dropdown on the admin's assign action.
@freezed
sealed class AdminStaff with _$AdminStaff {
  const factory AdminStaff({
    required String id,
    required String displayName,
    String? avatarUrl,
  }) = _AdminStaff;
}
