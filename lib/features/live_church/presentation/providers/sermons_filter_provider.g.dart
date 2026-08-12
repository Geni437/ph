// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sermons_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SermonsFilter)
final sermonsFilterProvider = SermonsFilterProvider._();

final class SermonsFilterProvider
    extends $NotifierProvider<SermonsFilter, SermonsFilterState> {
  SermonsFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sermonsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sermonsFilterHash();

  @$internal
  @override
  SermonsFilter create() => SermonsFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SermonsFilterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SermonsFilterState>(value),
    );
  }
}

String _$sermonsFilterHash() => r'd900316a5c5657762e74dd787718159ebb795b9d';

abstract class _$SermonsFilter extends $Notifier<SermonsFilterState> {
  SermonsFilterState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<SermonsFilterState, SermonsFilterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SermonsFilterState, SermonsFilterState>,
              SermonsFilterState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Search and category filtering happen client-side over the already
/// fetched [sermonsProvider] list — reasonable at a single church's
/// sermon-library scale, and avoids a server round-trip per keystroke.

@ProviderFor(filteredSermons)
final filteredSermonsProvider = FilteredSermonsProvider._();

/// Search and category filtering happen client-side over the already
/// fetched [sermonsProvider] list — reasonable at a single church's
/// sermon-library scale, and avoids a server round-trip per keystroke.

final class FilteredSermonsProvider
    extends $FunctionalProvider<List<Sermon>, List<Sermon>, List<Sermon>>
    with $Provider<List<Sermon>> {
  /// Search and category filtering happen client-side over the already
  /// fetched [sermonsProvider] list — reasonable at a single church's
  /// sermon-library scale, and avoids a server round-trip per keystroke.
  FilteredSermonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredSermonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredSermonsHash();

  @$internal
  @override
  $ProviderElement<List<Sermon>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Sermon> create(Ref ref) {
    return filteredSermons(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Sermon> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Sermon>>(value),
    );
  }
}

String _$filteredSermonsHash() => r'ebda7b6fa16a52d57d41a71dbeafc8da53401e9c';
