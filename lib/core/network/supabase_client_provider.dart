import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../logging/app_logger.dart';

part 'supabase_client_provider.g.dart';

/// Initializes the Supabase SDK exactly once. Phase 1 has no live project
/// yet, so when [Env.isSupabaseConfigured] is false this deliberately
/// no-ops rather than calling `Supabase.initialize` with empty
/// credentials — the app must boot cleanly either way.
@Riverpod(keepAlive: true)
class SupabaseInitializer extends _$SupabaseInitializer {
  @override
  Future<bool> build() async {
    if (!Env.isSupabaseConfigured) {
      AppLogger.warning(
        'Supabase is not configured (no --dart-define-from-file supplied); '
        'running without a backend connection.',
      );
      return false;
    }
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
    );
    return true;
  }
}

/// The active [SupabaseClient], or `null` while uninitialized/unconfigured.
/// Callers must handle the null case — there is no live backend in Phase 1.
@riverpod
SupabaseClient? supabaseClient(Ref ref) {
  final bool initialized = ref.watch(supabaseInitializerProvider).value ?? false;
  return initialized ? Supabase.instance.client : null;
}
