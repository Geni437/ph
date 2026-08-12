// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'testimonies_for_review_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Admin-only in practice — RLS returns every public-marked testimony
/// (pending and approved alike); a non-admin gets an empty list back,
/// not an error.

@ProviderFor(testimoniesForReview)
final testimoniesForReviewProvider = TestimoniesForReviewProvider._();

/// Admin-only in practice — RLS returns every public-marked testimony
/// (pending and approved alike); a non-admin gets an empty list back,
/// not an error.

final class TestimoniesForReviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CommunityTestimony>>,
          List<CommunityTestimony>,
          FutureOr<List<CommunityTestimony>>
        >
    with
        $FutureModifier<List<CommunityTestimony>>,
        $FutureProvider<List<CommunityTestimony>> {
  /// Admin-only in practice — RLS returns every public-marked testimony
  /// (pending and approved alike); a non-admin gets an empty list back,
  /// not an error.
  TestimoniesForReviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'testimoniesForReviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$testimoniesForReviewHash();

  @$internal
  @override
  $FutureProviderElement<List<CommunityTestimony>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CommunityTestimony>> create(Ref ref) {
    return testimoniesForReview(ref);
  }
}

String _$testimoniesForReviewHash() =>
    r'f3af4fee40989dffed3233c384c10c8560ab2fdd';
