// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_prayer_request_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A one-shot submit action — not family-keyed, since only one submit
/// form exists on screen at a time (unlike `MembershipViewModel`, which
/// needs a per-card loading state for a whole list of ministries).

@ProviderFor(SubmitPrayerRequestViewModel)
final submitPrayerRequestViewModelProvider =
    SubmitPrayerRequestViewModelProvider._();

/// A one-shot submit action — not family-keyed, since only one submit
/// form exists on screen at a time (unlike `MembershipViewModel`, which
/// needs a per-card loading state for a whole list of ministries).
final class SubmitPrayerRequestViewModelProvider
    extends $NotifierProvider<SubmitPrayerRequestViewModel, AsyncValue<void>> {
  /// A one-shot submit action — not family-keyed, since only one submit
  /// form exists on screen at a time (unlike `MembershipViewModel`, which
  /// needs a per-card loading state for a whole list of ministries).
  SubmitPrayerRequestViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'submitPrayerRequestViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$submitPrayerRequestViewModelHash();

  @$internal
  @override
  SubmitPrayerRequestViewModel create() => SubmitPrayerRequestViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$submitPrayerRequestViewModelHash() =>
    r'226614bf78bd9f16c05dcd1b9e776bc4ad196299';

/// A one-shot submit action — not family-keyed, since only one submit
/// form exists on screen at a time (unlike `MembershipViewModel`, which
/// needs a per-card loading state for a whole list of ministries).

abstract class _$SubmitPrayerRequestViewModel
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
