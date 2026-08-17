// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sermon_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both creating a new sermon/podcast and editing an existing one.
/// Only whether an id is passed to `save` decides which repository method
/// runs — the same shape `CatalogFormViewModel` established.

@ProviderFor(SermonFormViewModel)
final sermonFormViewModelProvider = SermonFormViewModelProvider._();

/// Backs both creating a new sermon/podcast and editing an existing one.
/// Only whether an id is passed to `save` decides which repository method
/// runs — the same shape `CatalogFormViewModel` established.
final class SermonFormViewModelProvider
    extends $NotifierProvider<SermonFormViewModel, AsyncValue<void>> {
  /// Backs both creating a new sermon/podcast and editing an existing one.
  /// Only whether an id is passed to `save` decides which repository method
  /// runs — the same shape `CatalogFormViewModel` established.
  SermonFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sermonFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sermonFormViewModelHash();

  @$internal
  @override
  SermonFormViewModel create() => SermonFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$sermonFormViewModelHash() =>
    r'b610fba75e544fb289a365adfd4150e3e7f05ac2';

/// Backs both creating a new sermon/podcast and editing an existing one.
/// Only whether an id is passed to `save` decides which repository method
/// runs — the same shape `CatalogFormViewModel` established.

abstract class _$SermonFormViewModel extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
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
    element.handleCreate(ref, build);
  }
}
