// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FundFormViewModel)
final fundFormViewModelProvider = FundFormViewModelProvider._();

final class FundFormViewModelProvider
    extends $NotifierProvider<FundFormViewModel, AsyncValue<void>> {
  FundFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fundFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fundFormViewModelHash();

  @$internal
  @override
  FundFormViewModel create() => FundFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$fundFormViewModelHash() => r'6ae65e629e60fc7d1a0523d968f59153d634df74';

abstract class _$FundFormViewModel extends $Notifier<AsyncValue<void>> {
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
