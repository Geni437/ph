// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verse_highlight_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(verseHighlightRepository)
final verseHighlightRepositoryProvider = VerseHighlightRepositoryProvider._();

final class VerseHighlightRepositoryProvider
    extends
        $FunctionalProvider<
          VerseHighlightRepository,
          VerseHighlightRepository,
          VerseHighlightRepository
        >
    with $Provider<VerseHighlightRepository> {
  VerseHighlightRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verseHighlightRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verseHighlightRepositoryHash();

  @$internal
  @override
  $ProviderElement<VerseHighlightRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VerseHighlightRepository create(Ref ref) {
    return verseHighlightRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VerseHighlightRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VerseHighlightRepository>(value),
    );
  }
}

String _$verseHighlightRepositoryHash() =>
    r'e5289eee8ea7dbe14b5f93ab00f33e09bdbc69ed';
