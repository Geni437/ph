/// Static, non-secret configuration. Nothing here varies by environment —
/// values that do (Supabase URL/keys) live in `Env` instead.
abstract final class AppConfig {
  static const String appName = 'Awaken City Church';
  static const String adminAppName = 'Awaken Admin';
  static const String appVersion = '1.0.0';

  /// Custom-scheme deep link Supabase redirects to after a password-reset
  /// email link is tapped. Must be registered in the Supabase project's
  /// Auth > URL Configuration once a live project exists, and match the
  /// intent-filter/CFBundleURLSchemes registered in the native projects.
  static const String passwordResetRedirectUrl =
      'kingdomplatform://reset-callback';
}
