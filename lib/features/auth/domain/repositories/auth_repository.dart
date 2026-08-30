import '../../../../core/error/result.dart';
import '../entities/app_user.dart';
import '../entities/auth_status.dart';

/// Domain-owned contract. The data layer supplies the concrete
/// implementation; presentation depends only on this abstraction.
abstract class AuthRepository {
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> sendPasswordResetEmail({required String email});

  /// Called from `ResetPasswordScreen` once the recovery deep link has
  /// established a temporary session; sets the new password.
  Future<Result<void>> completePasswordReset({required String newPassword});

  /// Windows fallback for the recovery deep link: there's no OS-level
  /// registration for `kingdomplatform://reset-callback` on desktop, so the
  /// admin pastes the full reset link from their email instead and this
  /// parses it to establish the same temporary session the deep link would
  /// have on mobile.
  Future<Result<void>> completePasswordResetFromLink({required String link});

  /// Emits whenever Supabase's `onAuthStateChange` fires (signedIn,
  /// signedOut, tokenRefreshed, passwordRecovery, initialSession).
  Stream<AuthStatus> get authStateChanges;

  AppUser? get currentUser;
}
