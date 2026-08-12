// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_profile_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's `profiles` row. Throws the `Failure` on error so it
/// surfaces through this provider's own `AsyncValue.error` — the same
/// `Result<T>`-unwrapping pattern used by every Church Hub section provider.

@ProviderFor(currentProfile)
final currentProfileProvider = CurrentProfileProvider._();

/// The signed-in user's `profiles` row. Throws the `Failure` on error so it
/// surfaces through this provider's own `AsyncValue.error` — the same
/// `Result<T>`-unwrapping pattern used by every Church Hub section provider.

final class CurrentProfileProvider
    extends $FunctionalProvider<AsyncValue<Profile>, Profile, FutureOr<Profile>>
    with $FutureModifier<Profile>, $FutureProvider<Profile> {
  /// The signed-in user's `profiles` row. Throws the `Failure` on error so it
  /// surfaces through this provider's own `AsyncValue.error` — the same
  /// `Result<T>`-unwrapping pattern used by every Church Hub section provider.
  CurrentProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentProfileProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentProfileHash();

  @$internal
  @override
  $FutureProviderElement<Profile> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Profile> create(Ref ref) {
    return currentProfile(ref);
  }
}

String _$currentProfileHash() => r'bbb5608eff2e920d6b0fb1c1c8f540e332bb14c5';
