// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'studio_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the engine is started; tests replace this with a stand-in server.

@ProviderFor(mixerEngineLauncher)
final mixerEngineLauncherProvider = MixerEngineLauncherProvider._();

/// How the engine is started; tests replace this with a stand-in server.

final class MixerEngineLauncherProvider
    extends
        $FunctionalProvider<
          Future<MixerEngineEndpoint> Function(),
          Future<MixerEngineEndpoint> Function(),
          Future<MixerEngineEndpoint> Function()
        >
    with $Provider<Future<MixerEngineEndpoint> Function()> {
  /// How the engine is started; tests replace this with a stand-in server.
  MixerEngineLauncherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mixerEngineLauncherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mixerEngineLauncherHash();

  @$internal
  @override
  $ProviderElement<Future<MixerEngineEndpoint> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<MixerEngineEndpoint> Function() create(Ref ref) {
    return mixerEngineLauncher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<MixerEngineEndpoint> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<MixerEngineEndpoint> Function()>(value),
    );
  }
}

String _$mixerEngineLauncherHash() =>
    r'e9a182cb26fdffb78edc8bdb79f52563ea39d1e2';

/// Latest monitor JPEGs by key (`program`, `preview`, or a camera deviceId).
/// Separate from [StudioController] so 30 fps of frames doesn't rebuild the
/// whole producer screen.

@ProviderFor(StudioFrames)
final studioFramesProvider = StudioFramesProvider._();

/// Latest monitor JPEGs by key (`program`, `preview`, or a camera deviceId).
/// Separate from [StudioController] so 30 fps of frames doesn't rebuild the
/// whole producer screen.
final class StudioFramesProvider
    extends $NotifierProvider<StudioFrames, Map<String, Uint8List>> {
  /// Latest monitor JPEGs by key (`program`, `preview`, or a camera deviceId).
  /// Separate from [StudioController] so 30 fps of frames doesn't rebuild the
  /// whole producer screen.
  StudioFramesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studioFramesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studioFramesHash();

  @$internal
  @override
  StudioFrames create() => StudioFrames();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, Uint8List> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, Uint8List>>(value),
    );
  }
}

String _$studioFramesHash() => r'9c899c49d69dbff2af9d9260f0e2849b5a860004';

/// Latest monitor JPEGs by key (`program`, `preview`, or a camera deviceId).
/// Separate from [StudioController] so 30 fps of frames doesn't rebuild the
/// whole producer screen.

abstract class _$StudioFrames extends $Notifier<Map<String, Uint8List>> {
  Map<String, Uint8List> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<Map<String, Uint8List>, Map<String, Uint8List>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, Uint8List>, Map<String, Uint8List>>,
              Map<String, Uint8List>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Drives `kingdom_mixer` (mixer/PROTOCOL.md §2): launches it, keeps the
/// control socket open, and turns operator actions into commands.

@ProviderFor(StudioController)
final studioControllerProvider = StudioControllerProvider._();

/// Drives `kingdom_mixer` (mixer/PROTOCOL.md §2): launches it, keeps the
/// control socket open, and turns operator actions into commands.
final class StudioControllerProvider
    extends $NotifierProvider<StudioController, StudioSession> {
  /// Drives `kingdom_mixer` (mixer/PROTOCOL.md §2): launches it, keeps the
  /// control socket open, and turns operator actions into commands.
  StudioControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studioControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studioControllerHash();

  @$internal
  @override
  StudioController create() => StudioController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StudioSession value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StudioSession>(value),
    );
  }
}

String _$studioControllerHash() => r'7d6f7799db9de64cb2f44885cdd61b98b528d5d2';

/// Drives `kingdom_mixer` (mixer/PROTOCOL.md §2): launches it, keeps the
/// control socket open, and turns operator actions into commands.

abstract class _$StudioController extends $Notifier<StudioSession> {
  StudioSession build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<StudioSession, StudioSession>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StudioSession, StudioSession>,
              StudioSession,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
