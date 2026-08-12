// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'testimony_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// the same reasoning `DreamEntryFormViewModel` used.

@ProviderFor(TestimonyFormViewModel)
final testimonyFormViewModelProvider = TestimonyFormViewModelProvider._();

/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// the same reasoning `DreamEntryFormViewModel` used.
final class TestimonyFormViewModelProvider
    extends $NotifierProvider<TestimonyFormViewModel, AsyncValue<void>> {
  /// Backs both the create and edit forms — one view model, since the
  /// fields are identical either way. A one-shot, non-family provider,
  /// the same reasoning `DreamEntryFormViewModel` used.
  TestimonyFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'testimonyFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$testimonyFormViewModelHash();

  @$internal
  @override
  TestimonyFormViewModel create() => TestimonyFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$testimonyFormViewModelHash() =>
    r'e3d05405c07cab392eed4cf5543c1ec2e1ef97a2';

/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// the same reasoning `DreamEntryFormViewModel` used.

abstract class _$TestimonyFormViewModel extends $Notifier<AsyncValue<void>> {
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
