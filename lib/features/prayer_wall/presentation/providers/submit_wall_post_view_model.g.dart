// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_wall_post_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A one-shot submit action — not family-keyed, since only one compose
/// form exists on screen at a time, the same reasoning
/// `SubmitPrayerRequestViewModel` used in Phase 7.

@ProviderFor(SubmitWallPostViewModel)
final submitWallPostViewModelProvider = SubmitWallPostViewModelProvider._();

/// A one-shot submit action — not family-keyed, since only one compose
/// form exists on screen at a time, the same reasoning
/// `SubmitPrayerRequestViewModel` used in Phase 7.
final class SubmitWallPostViewModelProvider
    extends $NotifierProvider<SubmitWallPostViewModel, AsyncValue<void>> {
  /// A one-shot submit action — not family-keyed, since only one compose
  /// form exists on screen at a time, the same reasoning
  /// `SubmitPrayerRequestViewModel` used in Phase 7.
  SubmitWallPostViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'submitWallPostViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$submitWallPostViewModelHash();

  @$internal
  @override
  SubmitWallPostViewModel create() => SubmitWallPostViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$submitWallPostViewModelHash() =>
    r'62867bb99a383d28bf593a6dcf76d9cd8ecd1acd';

/// A one-shot submit action — not family-keyed, since only one compose
/// form exists on screen at a time, the same reasoning
/// `SubmitPrayerRequestViewModel` used in Phase 7.

abstract class _$SubmitWallPostViewModel extends $Notifier<AsyncValue<void>> {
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
