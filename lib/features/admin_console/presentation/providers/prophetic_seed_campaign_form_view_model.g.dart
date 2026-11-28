// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prophetic_seed_campaign_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `prophetic_seed_campaign` is a singleton row — this view model only
/// ever updates it, the same "no id needed" reasoning
/// `ChurchSettingsFormViewModel` uses.

@ProviderFor(PropheticSeedCampaignFormViewModel)
final propheticSeedCampaignFormViewModelProvider =
    PropheticSeedCampaignFormViewModelProvider._();

/// `prophetic_seed_campaign` is a singleton row — this view model only
/// ever updates it, the same "no id needed" reasoning
/// `ChurchSettingsFormViewModel` uses.
final class PropheticSeedCampaignFormViewModelProvider
    extends
        $NotifierProvider<
          PropheticSeedCampaignFormViewModel,
          AsyncValue<void>
        > {
  /// `prophetic_seed_campaign` is a singleton row — this view model only
  /// ever updates it, the same "no id needed" reasoning
  /// `ChurchSettingsFormViewModel` uses.
  PropheticSeedCampaignFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'propheticSeedCampaignFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$propheticSeedCampaignFormViewModelHash();

  @$internal
  @override
  PropheticSeedCampaignFormViewModel create() =>
      PropheticSeedCampaignFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$propheticSeedCampaignFormViewModelHash() =>
    r'5ba7cf09e395b2e5c4b9d98803e58b096f68ca79';

/// `prophetic_seed_campaign` is a singleton row — this view model only
/// ever updates it, the same "no id needed" reasoning
/// `ChurchSettingsFormViewModel` uses.

abstract class _$PropheticSeedCampaignFormViewModel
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
