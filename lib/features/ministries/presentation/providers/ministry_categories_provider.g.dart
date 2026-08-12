// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministry_categories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ministryCategories)
final ministryCategoriesProvider = MinistryCategoriesProvider._();

final class MinistryCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MinistryCategory>>,
          List<MinistryCategory>,
          FutureOr<List<MinistryCategory>>
        >
    with
        $FutureModifier<List<MinistryCategory>>,
        $FutureProvider<List<MinistryCategory>> {
  MinistryCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ministryCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ministryCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<MinistryCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MinistryCategory>> create(Ref ref) {
    return ministryCategories(ref);
  }
}

String _$ministryCategoriesHash() =>
    r'44ea4e75d0cc9fe57dcfd8766a34a11a32751d11';
