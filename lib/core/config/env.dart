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

  /// Stripe's publishable key is not secret (unlike the secret key, which
  /// only ever lives in the Supabase Edge Functions' environment) — safe
  /// to embed in the app the same way the Supabase anon key is.
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
  );

  static bool get isStripeConfigured => stripePublishableKey.isNotEmpty;
}
