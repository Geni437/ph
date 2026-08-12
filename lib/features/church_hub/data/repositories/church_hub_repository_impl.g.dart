// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'church_hub_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(churchHubRepository)
final churchHubRepositoryProvider = ChurchHubRepositoryProvider._();

final class ChurchHubRepositoryProvider
    extends
        $FunctionalProvider<
          ChurchHubRepository,
          ChurchHubRepository,
          ChurchHubRepository
        >
    with $Provider<ChurchHubRepository> {
  ChurchHubRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'churchHubRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$churchHubRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChurchHubRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChurchHubRepository create(Ref ref) {
    return churchHubRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChurchHubRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChurchHubRepository>(value),
    );
  }
}

String _$churchHubRepositoryHash() =>
    r'a2b3b90bfc42fae3d8d5f1db81cb6534b860a3d2';
