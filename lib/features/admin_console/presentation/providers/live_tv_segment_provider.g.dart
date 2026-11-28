// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_tv_segment_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Imperative go-live/archive/delete, driving the admin screen. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.

@ProviderFor(LiveTvSegmentActionViewModel)
final liveTvSegmentActionViewModelProvider =
    LiveTvSegmentActionViewModelProvider._();

/// Imperative go-live/archive/delete, driving the admin screen. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.
final class LiveTvSegmentActionViewModelProvider
    extends $NotifierProvider<LiveTvSegmentActionViewModel, AsyncValue<void>> {
  /// Imperative go-live/archive/delete, driving the admin screen. Same
  /// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.
  LiveTvSegmentActionViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveTvSegmentActionViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveTvSegmentActionViewModelHash();

  @$internal
  @override
  LiveTvSegmentActionViewModel create() => LiveTvSegmentActionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$liveTvSegmentActionViewModelHash() =>
    r'715b770f43705a4e1afa3aa01e82bd919232205b';

/// Imperative go-live/archive/delete, driving the admin screen. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.

abstract class _$LiveTvSegmentActionViewModel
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
