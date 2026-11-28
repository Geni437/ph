// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_server_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mediaServerRemoteDataSource)
final mediaServerRemoteDataSourceProvider =
    MediaServerRemoteDataSourceProvider._();

final class MediaServerRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          MediaServerRemoteDataSource,
          MediaServerRemoteDataSource,
          MediaServerRemoteDataSource
        >
    with $Provider<MediaServerRemoteDataSource> {
  MediaServerRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaServerRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaServerRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<MediaServerRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MediaServerRemoteDataSource create(Ref ref) {
    return mediaServerRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaServerRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaServerRemoteDataSource>(value),
    );
  }
}

String _$mediaServerRemoteDataSourceHash() =>
    r'b5939c68f856b15070c56b47b8aac2707b02af09';

@ProviderFor(mediaServerItems)
final mediaServerItemsProvider = MediaServerItemsProvider._();

final class MediaServerItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MediaServerItem>>,
          List<MediaServerItem>,
          FutureOr<List<MediaServerItem>>
        >
    with
        $FutureModifier<List<MediaServerItem>>,
        $FutureProvider<List<MediaServerItem>> {
  MediaServerItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaServerItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaServerItemsHash();

  @$internal
  @override
  $FutureProviderElement<List<MediaServerItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MediaServerItem>> create(Ref ref) {
    return mediaServerItems(ref);
  }
}

String _$mediaServerItemsHash() => r'8d6690c830847190c13d3f610d5878c55c963646';

@ProviderFor(hostedPlayback)
final hostedPlaybackProvider = HostedPlaybackFamily._();

final class HostedPlaybackProvider
    extends
        $FunctionalProvider<
          AsyncValue<HostedPlayback>,
          HostedPlayback,
          FutureOr<HostedPlayback>
        >
    with $FutureModifier<HostedPlayback>, $FutureProvider<HostedPlayback> {
  HostedPlaybackProvider._({
    required HostedPlaybackFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'hostedPlaybackProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$hostedPlaybackHash();

  @override
  String toString() {
    return r'hostedPlaybackProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<HostedPlayback> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HostedPlayback> create(Ref ref) {
    final argument = this.argument as String;
    return hostedPlayback(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HostedPlaybackProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$hostedPlaybackHash() => r'3312a29d84a8fd0d8965d0abe7fed8acc0d88fdc';

final class HostedPlaybackFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<HostedPlayback>, String> {
  HostedPlaybackFamily._()
    : super(
        retry: null,
        name: r'hostedPlaybackProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HostedPlaybackProvider call(String url) =>
      HostedPlaybackProvider._(argument: url, from: this);

  @override
  String toString() => r'hostedPlaybackProvider';
}

@ProviderFor(tvSchedule)
final tvScheduleProvider = TvScheduleProvider._();

final class TvScheduleProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TvScheduleEntry>>,
          List<TvScheduleEntry>,
          FutureOr<List<TvScheduleEntry>>
        >
    with
        $FutureModifier<List<TvScheduleEntry>>,
        $FutureProvider<List<TvScheduleEntry>> {
  TvScheduleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tvScheduleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tvScheduleHash();

  @$internal
  @override
  $FutureProviderElement<List<TvScheduleEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TvScheduleEntry>> create(Ref ref) {
    return tvSchedule(ref);
  }
}

String _$tvScheduleHash() => r'3792b4fd9e341939c917dce46c75b305e97828c9';
