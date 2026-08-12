// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dream_journal_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dreamJournalRepository)
final dreamJournalRepositoryProvider = DreamJournalRepositoryProvider._();

final class DreamJournalRepositoryProvider
    extends
        $FunctionalProvider<
          DreamJournalRepository,
          DreamJournalRepository,
          DreamJournalRepository
        >
    with $Provider<DreamJournalRepository> {
  DreamJournalRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dreamJournalRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dreamJournalRepositoryHash();

  @$internal
  @override
  $ProviderElement<DreamJournalRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DreamJournalRepository create(Ref ref) {
    return dreamJournalRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DreamJournalRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DreamJournalRepository>(value),
    );
  }
}

String _$dreamJournalRepositoryHash() =>
    r'00044a0576cd959d1a31c7cd8490926f79e8fdbb';
