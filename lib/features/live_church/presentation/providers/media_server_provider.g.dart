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
