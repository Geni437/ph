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

  /// Where the media server's HLS is served (media-relay), a different host
  /// from the API.
  static const String mediaLiveBaseUrl = String.fromEnvironment(
    'MEDIA_LIVE_BASE_URL',
  );

  /// The 24/7 TV channel (`server/tv`), or null when not configured.
  static String? get tvChannelHlsUrl =>
      mediaLiveBaseUrl.isEmpty ? null : '$mediaLiveBaseUrl/hls/tv/channel/index.m3u8';

  /// Write-access token for the media server's upload routes
  /// (`API_AUTH_TOKEN` in `server/`). Comes from `env/admin.json`, which only
  /// admin builds pass as a second `--dart-define-from-file`, so it is never
  /// compiled into the public Members App.
  static const String mediaServerAdminToken = String.fromEnvironment(
    'MEDIA_SERVER_ADMIN_TOKEN',
  );
}
