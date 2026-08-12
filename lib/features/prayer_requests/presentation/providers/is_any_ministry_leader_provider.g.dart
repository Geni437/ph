// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'is_any_ministry_leader_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Derived from the already-fetched `ministriesProvider` list, the same
/// "derive from an already-fetched list" shape `filteredMinistriesProvider`
/// uses — not a new query. Purely a UX gate for showing the "Review
/// Requests" nav entry; RLS is what actually enforces review-queue
/// visibility.

@ProviderFor(isAnyMinistryLeader)
final isAnyMinistryLeaderProvider = IsAnyMinistryLeaderProvider._();

/// Derived from the already-fetched `ministriesProvider` list, the same
/// "derive from an already-fetched list" shape `filteredMinistriesProvider`
/// uses — not a new query. Purely a UX gate for showing the "Review
/// Requests" nav entry; RLS is what actually enforces review-queue
/// visibility.

final class IsAnyMinistryLeaderProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Derived from the already-fetched `ministriesProvider` list, the same
  /// "derive from an already-fetched list" shape `filteredMinistriesProvider`
  /// uses — not a new query. Purely a UX gate for showing the "Review
  /// Requests" nav entry; RLS is what actually enforces review-queue
  /// visibility.
  IsAnyMinistryLeaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isAnyMinistryLeaderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isAnyMinistryLeaderHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isAnyMinistryLeader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isAnyMinistryLeaderHash() =>
    r'5c47f5cecc09bead7d18b1afa6544b695dfe60ba';
