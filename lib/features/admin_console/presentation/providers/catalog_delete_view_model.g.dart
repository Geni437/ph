// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's delete action on one row of whichever table [spec]
/// identifies. Family-keyed by `(spec, id)` so one row's delete can
/// show a loading state without freezing every other row's delete
/// button too, the same reasoning `DeleteTestimonyViewModel` used.

@ProviderFor(CatalogDeleteViewModel)
final catalogDeleteViewModelProvider = CatalogDeleteViewModelFamily._();

/// An admin's delete action on one row of whichever table [spec]
/// identifies. Family-keyed by `(spec, id)` so one row's delete can
/// show a loading state without freezing every other row's delete
/// button too, the same reasoning `DeleteTestimonyViewModel` used.
final class CatalogDeleteViewModelProvider
    extends $NotifierProvider<CatalogDeleteViewModel, AsyncValue<void>> {
  /// An admin's delete action on one row of whichever table [spec]
  /// identifies. Family-keyed by `(spec, id)` so one row's delete can
  /// show a loading state without freezing every other row's delete
  /// button too, the same reasoning `DeleteTestimonyViewModel` used.
  CatalogDeleteViewModelProvider._({
    required CatalogDeleteViewModelFamily super.from,
    required (CatalogTableSpec, String) super.argument,
  }) : super(
         retry: null,
         name: r'catalogDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$catalogDeleteViewModelHash();

  @override
  String toString() {
    return r'catalogDeleteViewModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  CatalogDeleteViewModel create() => CatalogDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CatalogDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$catalogDeleteViewModelHash() =>
    r'f328842f044b7dbd1f20aa8a17771cd30316e039';

/// An admin's delete action on one row of whichever table [spec]
/// identifies. Family-keyed by `(spec, id)` so one row's delete can
/// show a loading state without freezing every other row's delete
/// button too, the same reasoning `DeleteTestimonyViewModel` used.

final class CatalogDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CatalogDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          (CatalogTableSpec, String)
        > {
  CatalogDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'catalogDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's delete action on one row of whichever table [spec]
  /// identifies. Family-keyed by `(spec, id)` so one row's delete can
  /// show a loading state without freezing every other row's delete
  /// button too, the same reasoning `DeleteTestimonyViewModel` used.

  CatalogDeleteViewModelProvider call(CatalogTableSpec spec, String id) =>
      CatalogDeleteViewModelProvider._(argument: (spec, id), from: this);

  @override
  String toString() => r'catalogDeleteViewModelProvider';
}

/// An admin's delete action on one row of whichever table [spec]
/// identifies. Family-keyed by `(spec, id)` so one row's delete can
/// show a loading state without freezing every other row's delete
/// button too, the same reasoning `DeleteTestimonyViewModel` used.

abstract class _$CatalogDeleteViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as (CatalogTableSpec, String);
  CatalogTableSpec get spec => _$args.$1;
  String get id => _$args.$2;

  AsyncValue<void> build(CatalogTableSpec spec, String id);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
