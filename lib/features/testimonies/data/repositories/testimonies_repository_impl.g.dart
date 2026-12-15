// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'testimonies_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(testimoniesRepository)
final testimoniesRepositoryProvider = TestimoniesRepositoryProvider._();

final class TestimoniesRepositoryProvider
    extends
        $FunctionalProvider<
          TestimoniesRepository,
          TestimoniesRepository,
          TestimoniesRepository
        >
    with $Provider<TestimoniesRepository> {
  TestimoniesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'testimoniesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$testimoniesRepositoryHash();

  @$internal
  @override
  $ProviderElement<TestimoniesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TestimoniesRepository create(Ref ref) {
    return testimoniesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TestimoniesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TestimoniesRepository>(value),
    );
  }
}

String _$testimoniesRepositoryHash() =>
    r'82388ff0b6f4c4d675ba4fed96ff3d47bccede4f';
