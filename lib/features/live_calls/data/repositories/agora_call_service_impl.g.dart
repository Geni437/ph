// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agora_call_service_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(agoraCallService)
final agoraCallServiceProvider = AgoraCallServiceProvider._();

final class AgoraCallServiceProvider
    extends
        $FunctionalProvider<
          AgoraCallService,
          AgoraCallService,
          AgoraCallService
        >
    with $Provider<AgoraCallService> {
  AgoraCallServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agoraCallServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agoraCallServiceHash();

  @$internal
  @override
  $ProviderElement<AgoraCallService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AgoraCallService create(Ref ref) {
    return agoraCallService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AgoraCallService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AgoraCallService>(value),
    );
  }
}

String _$agoraCallServiceHash() => r'dea3cd4738db5860e03ff739ab2f3816af442a8c';
