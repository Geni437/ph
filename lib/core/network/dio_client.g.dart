// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shared [Dio] instance for any HTTP call that doesn't go through the
/// Supabase SDK directly (e.g. future calls to a custom Edge Function
/// endpoint). Timeouts are conservative defaults suitable for mobile
/// networks.

@ProviderFor(dioClient)
final dioClientProvider = DioClientProvider._();

/// The shared [Dio] instance for any HTTP call that doesn't go through the
/// Supabase SDK directly (e.g. future calls to a custom Edge Function
/// endpoint). Timeouts are conservative defaults suitable for mobile
/// networks.

final class DioClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The shared [Dio] instance for any HTTP call that doesn't go through the
  /// Supabase SDK directly (e.g. future calls to a custom Edge Function
  /// endpoint). Timeouts are conservative defaults suitable for mobile
  /// networks.
  DioClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dioClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioClientHash() => r'aded2e46bdb5b723556ac5d1c8833b98f571b221';
