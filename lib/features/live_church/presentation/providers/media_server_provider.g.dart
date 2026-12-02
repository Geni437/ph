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

@ProviderFor(radioSchedule)
final radioScheduleProvider = RadioScheduleProvider._();

final class RadioScheduleProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RadioScheduleEntry>>,
          List<RadioScheduleEntry>,
          FutureOr<List<RadioScheduleEntry>>
        >
    with
        $FutureModifier<List<RadioScheduleEntry>>,
        $FutureProvider<List<RadioScheduleEntry>> {
  RadioScheduleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radioScheduleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radioScheduleHash();

  @$internal
  @override
  $FutureProviderElement<List<RadioScheduleEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RadioScheduleEntry>> create(Ref ref) {
    return radioSchedule(ref);
  }
}

String _$radioScheduleHash() => r'4f7993b621900c0afd8efd8975c36ac9a6b41d79';

/// What's on the radio now; refreshed every 15 s while watched.

@ProviderFor(radioNow)
final radioNowProvider = RadioNowProvider._();

/// What's on the radio now; refreshed every 15 s while watched.

final class RadioNowProvider
    extends
        $FunctionalProvider<AsyncValue<RadioNow>, RadioNow, FutureOr<RadioNow>>
    with $FutureModifier<RadioNow>, $FutureProvider<RadioNow> {
  /// What's on the radio now; refreshed every 15 s while watched.
  RadioNowProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radioNowProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radioNowHash();

  @$internal
  @override
  $FutureProviderElement<RadioNow> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<RadioNow> create(Ref ref) {
    return radioNow(ref);
  }
}

String _$radioNowHash() => r'9f0fdfa1d3eeafeeb57371b56d754acddd0f307f';

/// The radio studio's "play next" queue; refreshed every 15 s while watched.

@ProviderFor(radioQueue)
final radioQueueProvider = RadioQueueProvider._();

/// The radio studio's "play next" queue; refreshed every 15 s while watched.

final class RadioQueueProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RadioQueueEntry>>,
          List<RadioQueueEntry>,
          FutureOr<List<RadioQueueEntry>>
        >
    with
        $FutureModifier<List<RadioQueueEntry>>,
        $FutureProvider<List<RadioQueueEntry>> {
  /// The radio studio's "play next" queue; refreshed every 15 s while watched.
  RadioQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radioQueueProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radioQueueHash();

  @$internal
  @override
  $FutureProviderElement<List<RadioQueueEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RadioQueueEntry>> create(Ref ref) {
    return radioQueue(ref);
  }
}

String _$radioQueueHash() => r'2bcb04c11d154b7e11bdd3f05b8c7ecfebb37933';
