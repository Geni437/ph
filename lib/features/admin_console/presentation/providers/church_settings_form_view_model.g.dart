// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'church_settings_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `church_settings` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning
/// `LiveStreamStatusFormViewModel` uses for `live_stream_status`.

@ProviderFor(ChurchSettingsFormViewModel)
final churchSettingsFormViewModelProvider =
    ChurchSettingsFormViewModelProvider._();

/// `church_settings` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning
/// `LiveStreamStatusFormViewModel` uses for `live_stream_status`.
final class ChurchSettingsFormViewModelProvider
    extends $NotifierProvider<ChurchSettingsFormViewModel, AsyncValue<void>> {
  /// `church_settings` is a singleton row — this view model only ever
  /// updates it, the same "no id needed" reasoning
  /// `LiveStreamStatusFormViewModel` uses for `live_stream_status`.
  ChurchSettingsFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'churchSettingsFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$churchSettingsFormViewModelHash();

  @$internal
  @override
  ChurchSettingsFormViewModel create() => ChurchSettingsFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$churchSettingsFormViewModelHash() =>
    r'736780ac65816ea816776ea4175b0dac3a18aded';

/// `church_settings` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning
/// `LiveStreamStatusFormViewModel` uses for `live_stream_status`.

abstract class _$ChurchSettingsFormViewModel
    extends $Notifier<AsyncValue<void>> {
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
