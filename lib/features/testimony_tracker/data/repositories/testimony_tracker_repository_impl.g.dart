// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'testimony_tracker_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(testimonyTrackerRepository)
final testimonyTrackerRepositoryProvider =
    TestimonyTrackerRepositoryProvider._();

final class TestimonyTrackerRepositoryProvider
    extends
        $FunctionalProvider<
          TestimonyTrackerRepository,
          TestimonyTrackerRepository,
          TestimonyTrackerRepository
        >
    with $Provider<TestimonyTrackerRepository> {
  TestimonyTrackerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'testimonyTrackerRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$testimonyTrackerRepositoryHash();

  @$internal
  @override
  $ProviderElement<TestimonyTrackerRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TestimonyTrackerRepository create(Ref ref) {
    return testimonyTrackerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TestimonyTrackerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TestimonyTrackerRepository>(value),
    );
  }
}

String _$testimonyTrackerRepositoryHash() =>
    r'29aa5bd91052bdd435cf9296e447f8d713fae993';
