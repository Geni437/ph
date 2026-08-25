// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_live_stream_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminLiveStreamStatus)
final adminLiveStreamStatusProvider = AdminLiveStreamStatusProvider._();

final class AdminLiveStreamStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<LiveStreamStatus>,
          LiveStreamStatus,
          FutureOr<LiveStreamStatus>
        >
    with $FutureModifier<LiveStreamStatus>, $FutureProvider<LiveStreamStatus> {
  AdminLiveStreamStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminLiveStreamStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminLiveStreamStatusHash();

  @$internal
  @override
  $FutureProviderElement<LiveStreamStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LiveStreamStatus> create(Ref ref) {
    return adminLiveStreamStatus(ref);
  }
}

String _$adminLiveStreamStatusHash() =>
    r'bc75666a4dc5ebbcadea8493a777e5a0b085ee81';

/// Every service time regardless of active state — unlike
/// `getServiceTimes()`, which only returns active ones for the member
/// dashboard.

@ProviderFor(adminServiceTimes)
final adminServiceTimesProvider = AdminServiceTimesProvider._();

/// Every service time regardless of active state — unlike
/// `getServiceTimes()`, which only returns active ones for the member
/// dashboard.

final class AdminServiceTimesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ServiceTime>>,
          List<ServiceTime>,
          FutureOr<List<ServiceTime>>
        >
    with
        $FutureModifier<List<ServiceTime>>,
        $FutureProvider<List<ServiceTime>> {
  /// Every service time regardless of active state — unlike
  /// `getServiceTimes()`, which only returns active ones for the member
  /// dashboard.
  AdminServiceTimesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminServiceTimesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminServiceTimesHash();

  @$internal
  @override
  $FutureProviderElement<List<ServiceTime>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ServiceTime>> create(Ref ref) {
    return adminServiceTimes(ref);
  }
}

String _$adminServiceTimesHash() => r'25a7b50e48005ee7c930093c45cfad0524f568fc';

/// Every program slot regardless of active state — unlike
/// `liveTvProgramsProvider`, which only returns active ones for the
/// member-facing program guide.

@ProviderFor(adminLiveTvPrograms)
final adminLiveTvProgramsProvider = AdminLiveTvProgramsProvider._();

/// Every program slot regardless of active state — unlike
/// `liveTvProgramsProvider`, which only returns active ones for the
/// member-facing program guide.

final class AdminLiveTvProgramsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveTvProgram>>,
          List<LiveTvProgram>,
          FutureOr<List<LiveTvProgram>>
        >
    with
        $FutureModifier<List<LiveTvProgram>>,
        $FutureProvider<List<LiveTvProgram>> {
  /// Every program slot regardless of active state — unlike
  /// `liveTvProgramsProvider`, which only returns active ones for the
  /// member-facing program guide.
  AdminLiveTvProgramsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminLiveTvProgramsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminLiveTvProgramsHash();

  @$internal
  @override
  $FutureProviderElement<List<LiveTvProgram>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveTvProgram>> create(Ref ref) {
    return adminLiveTvPrograms(ref);
  }
}

String _$adminLiveTvProgramsHash() =>
    r'f18a07725b6a1c8df1e7f5ade7a14e467f934724';
