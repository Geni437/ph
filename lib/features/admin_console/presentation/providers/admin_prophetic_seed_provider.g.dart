// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_prophetic_seed_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminPropheticSeedCampaign)
final adminPropheticSeedCampaignProvider =
    AdminPropheticSeedCampaignProvider._();

final class AdminPropheticSeedCampaignProvider
    extends
        $FunctionalProvider<
          AsyncValue<PropheticSeedCampaign>,
          PropheticSeedCampaign,
          FutureOr<PropheticSeedCampaign>
        >
    with
        $FutureModifier<PropheticSeedCampaign>,
        $FutureProvider<PropheticSeedCampaign> {
  AdminPropheticSeedCampaignProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminPropheticSeedCampaignProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminPropheticSeedCampaignHash();

  @$internal
  @override
  $FutureProviderElement<PropheticSeedCampaign> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PropheticSeedCampaign> create(Ref ref) {
    return adminPropheticSeedCampaign(ref);
  }
}

String _$adminPropheticSeedCampaignHash() =>
    r'7435cb7ce56abbb0179d55f4f1ecc56b7f73cf8e';

@ProviderFor(adminPropheticSeedPrayers)
final adminPropheticSeedPrayersProvider = AdminPropheticSeedPrayersProvider._();

final class AdminPropheticSeedPrayersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PropheticSeedPrayer>>,
          List<PropheticSeedPrayer>,
          FutureOr<List<PropheticSeedPrayer>>
        >
    with
        $FutureModifier<List<PropheticSeedPrayer>>,
        $FutureProvider<List<PropheticSeedPrayer>> {
  AdminPropheticSeedPrayersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminPropheticSeedPrayersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminPropheticSeedPrayersHash();

  @$internal
  @override
  $FutureProviderElement<List<PropheticSeedPrayer>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PropheticSeedPrayer>> create(Ref ref) {
    return adminPropheticSeedPrayers(ref);
  }
}

String _$adminPropheticSeedPrayersHash() =>
    r'98e03cbfbb73652390eaf86354ab39057f7ec620';
