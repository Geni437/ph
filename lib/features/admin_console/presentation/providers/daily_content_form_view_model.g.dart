// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_content_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DailyContentFormViewModel)
final dailyContentFormViewModelProvider = DailyContentFormViewModelProvider._();

final class DailyContentFormViewModelProvider
    extends $NotifierProvider<DailyContentFormViewModel, AsyncValue<void>> {
  DailyContentFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyContentFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyContentFormViewModelHash();

  @$internal
  @override
  DailyContentFormViewModel create() => DailyContentFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$dailyContentFormViewModelHash() =>
    r'fd7120649a364e4a176f48310a3db5c3928d6a4e';

abstract class _$DailyContentFormViewModel extends $Notifier<AsyncValue<void>> {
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
