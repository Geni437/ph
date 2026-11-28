/// Typed reader for build-time configuration, supplied via
/// `--dart-define-from-file=env/dev.json` (see `env/dev.json.example`).
/// Values default to empty strings rather than throwing — Phase 1 has no
/// live Supabase project yet, and the app must still boot cleanly without
/// real keys configured.
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Base URL of the self-hosted media server (see `server/`) — the
  /// church's own box today, a data centre later, so this is
  /// environment config, never hardcoded.
  static const String mediaServerBaseUrl = String.fromEnvironment(
    'MEDIA_SERVER_BASE_URL',
  );

  static bool get isMediaServerConfigured => mediaServerBaseUrl.isNotEmpty;
}
