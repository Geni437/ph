import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// App-facing shape of the authenticated principal. Named `AppUser` rather
/// than `AuthUser` because `supabase_flutter` (via `package:supabase`)
/// already exports its own `AuthUser` class, which collides. Deliberately
/// excludes session/token fields — the SDK already persists the session,
/// and the domain layer only needs to know *who* is signed in.
@freezed
sealed class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String email,
    required bool emailConfirmed,
    String? displayName,
  }) = _AppUser;
}
