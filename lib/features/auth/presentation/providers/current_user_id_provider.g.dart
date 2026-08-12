// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_user_id_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shared by every provider (across features) that needs the signed-in
/// user's id — same `Failure`-throwing pattern as `currentProfileProvider`.
/// Originally lived in `live_church` (its first user); promoted here once
/// `giving` needed the exact same logic, since it's fundamentally an
/// auth-derived concern, not feature-specific.

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

/// Shared by every provider (across features) that needs the signed-in
/// user's id — same `Failure`-throwing pattern as `currentProfileProvider`.
/// Originally lived in `live_church` (its first user); promoted here once
/// `giving` needed the exact same logic, since it's fundamentally an
/// auth-derived concern, not feature-specific.

final class CurrentUserIdProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// Shared by every provider (across features) that needs the signed-in
  /// user's id — same `Failure`-throwing pattern as `currentProfileProvider`.
  /// Originally lived in `live_church` (its first user); promoted here once
  /// `giving` needed the exact same logic, since it's fundamentally an
  /// auth-derived concern, not feature-specific.
  CurrentUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentUserIdHash() => r'aefcef8a345a8d55046139ab5efdf89c351bf90d';
