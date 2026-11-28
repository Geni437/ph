// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prophetic_seed_campaign_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reads the singleton `prophetic_seed_campaign` row. `PropheticSeedScreen`
/// falls back to its own hardcoded copy on loading/error rather than
/// blocking the whole screen on this one query.

@ProviderFor(propheticSeedCampaign)
final propheticSeedCampaignProvider = PropheticSeedCampaignProvider._();

/// Reads the singleton `prophetic_seed_campaign` row. `PropheticSeedScreen`
/// falls back to its own hardcoded copy on loading/error rather than
/// blocking the whole screen on this one query.

final class PropheticSeedCampaignProvider
    extends
        $FunctionalProvider<
          AsyncValue<PropheticSeedCampaign>,
          PropheticSeedCampaign,
          FutureOr<PropheticSeedCampaign>
        >
    with
        $FutureModifier<PropheticSeedCampaign>,
        $FutureProvider<PropheticSeedCampaign> {
  /// Reads the singleton `prophetic_seed_campaign` row. `PropheticSeedScreen`
  /// falls back to its own hardcoded copy on loading/error rather than
  /// blocking the whole screen on this one query.
  PropheticSeedCampaignProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'propheticSeedCampaignProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$propheticSeedCampaignHash();

  @$internal
  @override
  $FutureProviderElement<PropheticSeedCampaign> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PropheticSeedCampaign> create(Ref ref) {
    return propheticSeedCampaign(ref);
  }
}

String _$propheticSeedCampaignHash() =>
    r'48a08e7616d006d3ce70fb7cb2c4c4cfb175ffe4';
