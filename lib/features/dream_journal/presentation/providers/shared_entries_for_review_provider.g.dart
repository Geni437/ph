// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_entries_for_review_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Admin-only in practice — RLS returns rows only where `is_shared`
/// is true; a non-admin gets an empty list back, not an error.

@ProviderFor(sharedEntriesForReview)
final sharedEntriesForReviewProvider = SharedEntriesForReviewProvider._();

/// Admin-only in practice — RLS returns rows only where `is_shared`
/// is true; a non-admin gets an empty list back, not an error.

final class SharedEntriesForReviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminDreamEntry>>,
          List<AdminDreamEntry>,
          FutureOr<List<AdminDreamEntry>>
        >
    with
        $FutureModifier<List<AdminDreamEntry>>,
        $FutureProvider<List<AdminDreamEntry>> {
  /// Admin-only in practice — RLS returns rows only where `is_shared`
  /// is true; a non-admin gets an empty list back, not an error.
  SharedEntriesForReviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedEntriesForReviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedEntriesForReviewHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminDreamEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminDreamEntry>> create(Ref ref) {
    return sharedEntriesForReview(ref);
  }
}

String _$sharedEntriesForReviewHash() =>
    r'ac9f838a1d3a9555ef9c089ca18e1489002141de';
