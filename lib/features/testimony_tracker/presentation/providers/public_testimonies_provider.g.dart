// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_testimonies_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The church-wide feed — RLS guarantees every row here is public and
/// approved, regardless of the caller's role.

@ProviderFor(publicTestimonies)
final publicTestimoniesProvider = PublicTestimoniesProvider._();

/// The church-wide feed — RLS guarantees every row here is public and
/// approved, regardless of the caller's role.

final class PublicTestimoniesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CommunityTestimony>>,
          List<CommunityTestimony>,
          FutureOr<List<CommunityTestimony>>
        >
    with
        $FutureModifier<List<CommunityTestimony>>,
        $FutureProvider<List<CommunityTestimony>> {
  /// The church-wide feed — RLS guarantees every row here is public and
  /// approved, regardless of the caller's role.
  PublicTestimoniesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'publicTestimoniesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$publicTestimoniesHash();

  @$internal
  @override
  $FutureProviderElement<List<CommunityTestimony>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CommunityTestimony>> create(Ref ref) {
    return publicTestimonies(ref);
  }
}

String _$publicTestimoniesHash() => r'6726fa4c0f425fd066dff7ab0b594bc7790979fd';
