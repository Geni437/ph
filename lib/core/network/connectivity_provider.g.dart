// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Streams `true` while the device has *some* network transport reachable
/// (wifi/mobile/etc.), `false` when none. This is graceful-degradation
/// connectivity detection only — no local cache, no write queue.

@ProviderFor(isOnline)
final isOnlineProvider = IsOnlineProvider._();

/// Streams `true` while the device has *some* network transport reachable
/// (wifi/mobile/etc.), `false` when none. This is graceful-degradation
/// connectivity detection only — no local cache, no write queue.

final class IsOnlineProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Streams `true` while the device has *some* network transport reachable
  /// (wifi/mobile/etc.), `false` when none. This is graceful-degradation
  /// connectivity detection only — no local cache, no write queue.
  IsOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOnlineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOnlineHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return isOnline(ref);
  }
}

String _$isOnlineHash() => r'ff5270fa8a341d18794b9b3be47d401e896fff98';
