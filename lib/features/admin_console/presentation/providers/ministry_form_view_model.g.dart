// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministry_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MinistryFormViewModel)
final ministryFormViewModelProvider = MinistryFormViewModelProvider._();

final class MinistryFormViewModelProvider
    extends $NotifierProvider<MinistryFormViewModel, AsyncValue<void>> {
  MinistryFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ministryFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ministryFormViewModelHash();

  @$internal
  @override
  MinistryFormViewModel create() => MinistryFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$ministryFormViewModelHash() =>
    r'bc89a42a1221c42f1fffa1b563affc70afce1875';

abstract class _$MinistryFormViewModel extends $Notifier<AsyncValue<void>> {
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
