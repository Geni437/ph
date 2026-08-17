// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'church_settings_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(churchSettingsRepository)
final churchSettingsRepositoryProvider = ChurchSettingsRepositoryProvider._();

final class ChurchSettingsRepositoryProvider
    extends
        $FunctionalProvider<
          ChurchSettingsRepository,
          ChurchSettingsRepository,
          ChurchSettingsRepository
        >
    with $Provider<ChurchSettingsRepository> {
  ChurchSettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'churchSettingsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$churchSettingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChurchSettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChurchSettingsRepository create(Ref ref) {
    return churchSettingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChurchSettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChurchSettingsRepository>(value),
    );
  }
}

String _$churchSettingsRepositoryHash() =>
    r'e2af2441aaced7dcb5b91a66a2f7efd4c61b6a83';
