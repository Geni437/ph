// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bibleStudyRepository)
final bibleStudyRepositoryProvider = BibleStudyRepositoryProvider._();

final class BibleStudyRepositoryProvider
    extends
        $FunctionalProvider<
          BibleStudyRepository,
          BibleStudyRepository,
          BibleStudyRepository
        >
    with $Provider<BibleStudyRepository> {
  BibleStudyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bibleStudyRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyRepositoryHash();

  @$internal
  @override
  $ProviderElement<BibleStudyRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BibleStudyRepository create(Ref ref) {
    return bibleStudyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BibleStudyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BibleStudyRepository>(value),
    );
  }
}

String _$bibleStudyRepositoryHash() =>
    r'50280cdcd7fa236f33bd0fec78ec6f02b99a1c0e';
