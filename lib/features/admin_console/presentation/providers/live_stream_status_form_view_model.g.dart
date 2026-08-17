// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_stream_status_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `live_stream_status` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning `updateLiveStreamStatus`
/// itself documents.

@ProviderFor(LiveStreamStatusFormViewModel)
final liveStreamStatusFormViewModelProvider =
    LiveStreamStatusFormViewModelProvider._();

/// `live_stream_status` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning `updateLiveStreamStatus`
/// itself documents.
final class LiveStreamStatusFormViewModelProvider
    extends $NotifierProvider<LiveStreamStatusFormViewModel, AsyncValue<void>> {
  /// `live_stream_status` is a singleton row — this view model only ever
  /// updates it, the same "no id needed" reasoning `updateLiveStreamStatus`
  /// itself documents.
  LiveStreamStatusFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveStreamStatusFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveStreamStatusFormViewModelHash();

  @$internal
  @override
  LiveStreamStatusFormViewModel create() => LiveStreamStatusFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$liveStreamStatusFormViewModelHash() =>
    r'6215a56216c84cc4d3bc974b21ef08087eaa1956';

/// `live_stream_status` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning `updateLiveStreamStatus`
/// itself documents.

abstract class _$LiveStreamStatusFormViewModel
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
