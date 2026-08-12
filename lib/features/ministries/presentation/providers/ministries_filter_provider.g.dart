// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministries_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MinistriesFilter)
final ministriesFilterProvider = MinistriesFilterProvider._();

final class MinistriesFilterProvider
    extends $NotifierProvider<MinistriesFilter, MinistriesFilterState> {
  MinistriesFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ministriesFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ministriesFilterHash();

  @$internal
  @override
  MinistriesFilter create() => MinistriesFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MinistriesFilterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MinistriesFilterState>(value),
    );
  }
}

String _$ministriesFilterHash() => r'71358a40cd8ddb5aaa58015cb7fdf64b230eed77';

abstract class _$MinistriesFilter extends $Notifier<MinistriesFilterState> {
  MinistriesFilterState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<MinistriesFilterState, MinistriesFilterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MinistriesFilterState, MinistriesFilterState>,
              MinistriesFilterState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Search and category filtering happen client-side over the already
/// fetched [ministriesProvider] list — same reasoning `events`'
/// `filteredEventsProvider` uses.

@ProviderFor(filteredMinistries)
final filteredMinistriesProvider = FilteredMinistriesProvider._();

/// Search and category filtering happen client-side over the already
/// fetched [ministriesProvider] list — same reasoning `events`'
/// `filteredEventsProvider` uses.

final class FilteredMinistriesProvider
    extends $FunctionalProvider<List<Ministry>, List<Ministry>, List<Ministry>>
    with $Provider<List<Ministry>> {
  /// Search and category filtering happen client-side over the already
  /// fetched [ministriesProvider] list — same reasoning `events`'
  /// `filteredEventsProvider` uses.
  FilteredMinistriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredMinistriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredMinistriesHash();

  @$internal
  @override
  $ProviderElement<List<Ministry>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Ministry> create(Ref ref) {
    return filteredMinistries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Ministry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Ministry>>(value),
    );
  }
}

String _$filteredMinistriesHash() =>
    r'90a2091fe1ec8adcc59ca7d2a1ae54bb70144ee0';
