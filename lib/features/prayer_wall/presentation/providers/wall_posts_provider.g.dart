// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wall_posts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(wallPosts)
final wallPostsProvider = WallPostsProvider._();

final class WallPostsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PrayerWallPost>>,
          List<PrayerWallPost>,
          FutureOr<List<PrayerWallPost>>
        >
    with
        $FutureModifier<List<PrayerWallPost>>,
        $FutureProvider<List<PrayerWallPost>> {
  WallPostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wallPostsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wallPostsHash();

  @$internal
  @override
  $FutureProviderElement<List<PrayerWallPost>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PrayerWallPost>> create(Ref ref) {
    return wallPosts(ref);
  }
}

String _$wallPostsHash() => r'232170d2f5d6c151e6e3f3f2a6d4c73356b30e4d';
