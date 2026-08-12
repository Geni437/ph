import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

enum UserRole {
  member,
  admin;

  static UserRole fromRaw(String raw) => switch (raw) {
    'admin' => UserRole.admin,
    _ => UserRole.member,
  };
}

/// Domain shape of a `profiles` row — the public-safe profile data that
/// extends `auth.users`. Never carries the raw Supabase row type up from
/// the data layer.
@freezed
sealed class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String displayName,
    required UserRole role,
    String? avatarUrl,
  }) = _Profile;
}
