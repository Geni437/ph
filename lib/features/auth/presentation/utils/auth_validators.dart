final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Shared field validators used by Login/Register/ForgotPassword/
/// ResetPassword — extracted up front since all four screens need email
/// and/or password validation, not discovered after the fact.
abstract final class AuthValidators {
  static String? email(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your email address.';
    if (!_emailPattern.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String? value) {
    final String input = value ?? '';
    if (input.isEmpty) return 'Enter a password.';
    if (input.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  static String? displayName(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your name.';
    if (trimmed.length > 80) return 'Name must be 80 characters or fewer.';
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    final String input = value ?? '';
    if (input.isEmpty) return 'Re-enter your password.';
    if (input != originalPassword) return 'Passwords do not match.';
    return null;
  }
}
