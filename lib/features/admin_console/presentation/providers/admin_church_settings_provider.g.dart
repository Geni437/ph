// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_church_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminChurchSettings)
final adminChurchSettingsProvider = AdminChurchSettingsProvider._();

final class AdminChurchSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChurchSettings>,
          ChurchSettings,
          FutureOr<ChurchSettings>
        >
    with $FutureModifier<ChurchSettings>, $FutureProvider<ChurchSettings> {
  AdminChurchSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminChurchSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminChurchSettingsHash();

  @$internal
  @override
  $FutureProviderElement<ChurchSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChurchSettings> create(Ref ref) {
    return adminChurchSettings(ref);
  }
}

String _$adminChurchSettingsHash() =>
    r'd4943ba8f4f90185f47fed5e9c3b667d71988d7a';
