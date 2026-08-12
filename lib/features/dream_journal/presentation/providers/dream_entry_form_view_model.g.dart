// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dream_entry_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// since only one compose/edit form exists on screen at a time, the
/// same reasoning `SubmitPrayerRequestViewModel` used.

@ProviderFor(DreamEntryFormViewModel)
final dreamEntryFormViewModelProvider = DreamEntryFormViewModelProvider._();

/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// since only one compose/edit form exists on screen at a time, the
/// same reasoning `SubmitPrayerRequestViewModel` used.
final class DreamEntryFormViewModelProvider
    extends $NotifierProvider<DreamEntryFormViewModel, AsyncValue<void>> {
  /// Backs both the create and edit forms — one view model, since the
  /// fields are identical either way. A one-shot, non-family provider,
  /// since only one compose/edit form exists on screen at a time, the
  /// same reasoning `SubmitPrayerRequestViewModel` used.
  DreamEntryFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dreamEntryFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dreamEntryFormViewModelHash();

  @$internal
  @override
  DreamEntryFormViewModel create() => DreamEntryFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$dreamEntryFormViewModelHash() =>
    r'59124dd1149710978af56489c787432ab6433173';

/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// since only one compose/edit form exists on screen at a time, the
/// same reasoning `SubmitPrayerRequestViewModel` used.

abstract class _$DreamEntryFormViewModel extends $Notifier<AsyncValue<void>> {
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
