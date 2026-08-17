// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both creating a new row and editing an existing one for
/// whichever table [spec] identifies — one view model instance per
/// table (family-keyed by [spec]), branching create-vs-update on
/// whether an id was passed to `save`, the same shape
/// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.

@ProviderFor(CatalogFormViewModel)
final catalogFormViewModelProvider = CatalogFormViewModelFamily._();

/// Backs both creating a new row and editing an existing one for
/// whichever table [spec] identifies — one view model instance per
/// table (family-keyed by [spec]), branching create-vs-update on
/// whether an id was passed to `save`, the same shape
/// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.
final class CatalogFormViewModelProvider
    extends $NotifierProvider<CatalogFormViewModel, AsyncValue<void>> {
  /// Backs both creating a new row and editing an existing one for
  /// whichever table [spec] identifies — one view model instance per
  /// table (family-keyed by [spec]), branching create-vs-update on
  /// whether an id was passed to `save`, the same shape
  /// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.
  CatalogFormViewModelProvider._({
    required CatalogFormViewModelFamily super.from,
    required CatalogTableSpec super.argument,
  }) : super(
         retry: null,
         name: r'catalogFormViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$catalogFormViewModelHash();

  @override
  String toString() {
    return r'catalogFormViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CatalogFormViewModel create() => CatalogFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CatalogFormViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$catalogFormViewModelHash() =>
    r'1f73b43909681062e4309f3e6f81a5333a3ae784';

/// Backs both creating a new row and editing an existing one for
/// whichever table [spec] identifies — one view model instance per
/// table (family-keyed by [spec]), branching create-vs-update on
/// whether an id was passed to `save`, the same shape
/// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.

final class CatalogFormViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CatalogFormViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          CatalogTableSpec
        > {
  CatalogFormViewModelFamily._()
    : super(
        retry: null,
        name: r'catalogFormViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Backs both creating a new row and editing an existing one for
  /// whichever table [spec] identifies — one view model instance per
  /// table (family-keyed by [spec]), branching create-vs-update on
  /// whether an id was passed to `save`, the same shape
  /// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.

  CatalogFormViewModelProvider call(CatalogTableSpec spec) =>
      CatalogFormViewModelProvider._(argument: spec, from: this);

  @override
  String toString() => r'catalogFormViewModelProvider';
}

/// Backs both creating a new row and editing an existing one for
/// whichever table [spec] identifies — one view model instance per
/// table (family-keyed by [spec]), branching create-vs-update on
/// whether an id was passed to `save`, the same shape
/// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.

abstract class _$CatalogFormViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as CatalogTableSpec;
  CatalogTableSpec get spec => _$args;

  AsyncValue<void> build(CatalogTableSpec spec);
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
    element.handleCreate(ref, () => build(_$args));
  }
}
