// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'featured_sermon_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(featuredSermon)
final featuredSermonProvider = FeaturedSermonProvider._();

final class FeaturedSermonProvider
    extends
        $FunctionalProvider<
          AsyncValue<FeaturedSermon?>,
          FeaturedSermon?,
          FutureOr<FeaturedSermon?>
        >
    with $FutureModifier<FeaturedSermon?>, $FutureProvider<FeaturedSermon?> {
  FeaturedSermonProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'featuredSermonProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$featuredSermonHash();

  @$internal
  @override
  $FutureProviderElement<FeaturedSermon?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<FeaturedSermon?> create(Ref ref) {
    return featuredSermon(ref);
  }
}

String _$featuredSermonHash() => r'e8a606d661e2b5e2b12f5ccd1bf92e923e30c10c';
