import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_user.dart';

part 'auth_status.freezed.dart';

/// What routing reacts to. `unknown` covers the brief window before the
/// SDK's persisted-session restore resolves, so the router doesn't bounce
/// to `/login` before that settles.
@freezed
sealed class AuthStatus with _$AuthStatus {
  const factory AuthStatus.unknown() = AuthStatusUnknown;

  const factory AuthStatus.authenticated(AppUser user) =
      AuthStatusAuthenticated;

  const factory AuthStatus.unauthenticated() = AuthStatusUnauthenticated;
}
