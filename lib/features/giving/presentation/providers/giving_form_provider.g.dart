// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'giving_form_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The in-progress gift being composed on `GivingScreen` — fund, amount,
/// and frequency selection. Reset after a successful gift so the screen
/// starts fresh rather than showing a stale amount.

@ProviderFor(GivingForm)
final givingFormProvider = GivingFormProvider._();

/// The in-progress gift being composed on `GivingScreen` — fund, amount,
/// and frequency selection. Reset after a successful gift so the screen
/// starts fresh rather than showing a stale amount.
final class GivingFormProvider
    extends $NotifierProvider<GivingForm, GivingFormState> {
  /// The in-progress gift being composed on `GivingScreen` — fund, amount,
  /// and frequency selection. Reset after a successful gift so the screen
  /// starts fresh rather than showing a stale amount.
  GivingFormProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'givingFormProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$givingFormHash();

  @$internal
  @override
  GivingForm create() => GivingForm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GivingFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GivingFormState>(value),
    );
  }
}

String _$givingFormHash() => r'54a2451c21857b1b9e5031f09139188b4e1b1e2f';

/// The in-progress gift being composed on `GivingScreen` — fund, amount,
/// and frequency selection. Reset after a successful gift so the screen
/// starts fresh rather than showing a stale amount.

abstract class _$GivingForm extends $Notifier<GivingFormState> {
  GivingFormState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<GivingFormState, GivingFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GivingFormState, GivingFormState>,
              GivingFormState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
