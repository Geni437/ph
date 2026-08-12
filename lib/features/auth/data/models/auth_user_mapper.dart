import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';

/// Keeps `supabase_flutter` types out of the domain layer.
abstract final class AuthUserMapper {
  static AppUser fromSupabaseUser(User user) {
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      emailConfirmed: user.emailConfirmedAt != null,
      displayName: user.userMetadata?['display_name'] as String?,
    );
  }
}
