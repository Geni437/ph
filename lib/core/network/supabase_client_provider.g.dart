// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supabase_client_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Initializes the Supabase SDK exactly once. Phase 1 has no live project
/// yet, so when [Env.isSupabaseConfigured] is false this deliberately
/// no-ops rather than calling `Supabase.initialize` with empty
/// credentials — the app must boot cleanly either way.

@ProviderFor(SupabaseInitializer)
final supabaseInitializerProvider = SupabaseInitializerProvider._();

/// Initializes the Supabase SDK exactly once. Phase 1 has no live project
/// yet, so when [Env.isSupabaseConfigured] is false this deliberately
/// no-ops rather than calling `Supabase.initialize` with empty
/// credentials — the app must boot cleanly either way.
final class SupabaseInitializerProvider
    extends $AsyncNotifierProvider<SupabaseInitializer, bool> {
  /// Initializes the Supabase SDK exactly once. Phase 1 has no live project
  /// yet, so when [Env.isSupabaseConfigured] is false this deliberately
  /// no-ops rather than calling `Supabase.initialize` with empty
  /// credentials — the app must boot cleanly either way.
  SupabaseInitializerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supabaseInitializerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supabaseInitializerHash();

  @$internal
  @override
  SupabaseInitializer create() => SupabaseInitializer();
}

String _$supabaseInitializerHash() =>
    r'97ba2deff84f3c28efdc2487dff2c2e1cfc6a26e';

/// Initializes the Supabase SDK exactly once. Phase 1 has no live project
/// yet, so when [Env.isSupabaseConfigured] is false this deliberately
/// no-ops rather than calling `Supabase.initialize` with empty
/// credentials — the app must boot cleanly either way.

abstract class _$SupabaseInitializer extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// The active [SupabaseClient], or `null` while uninitialized/unconfigured.
/// Callers must handle the null case — there is no live backend in Phase 1.

@ProviderFor(supabaseClient)
final supabaseClientProvider = SupabaseClientProvider._();

/// The active [SupabaseClient], or `null` while uninitialized/unconfigured.
/// Callers must handle the null case — there is no live backend in Phase 1.

final class SupabaseClientProvider
    extends
        $FunctionalProvider<SupabaseClient?, SupabaseClient?, SupabaseClient?>
    with $Provider<SupabaseClient?> {
  /// The active [SupabaseClient], or `null` while uninitialized/unconfigured.
  /// Callers must handle the null case — there is no live backend in Phase 1.
  SupabaseClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supabaseClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supabaseClientHash();

  @$internal
  @override
  $ProviderElement<SupabaseClient?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SupabaseClient? create(Ref ref) {
    return supabaseClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SupabaseClient? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SupabaseClient?>(value),
    );
  }
}

String _$supabaseClientHash() => r'aa4bab0ef92658fad5e31ea0b1e13ba5f0938d1e';
