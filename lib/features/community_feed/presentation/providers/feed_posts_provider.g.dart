// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_posts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every post, newest first — open to every authenticated member (RLS
/// grants open select).

@ProviderFor(feedPosts)
final feedPostsProvider = FeedPostsProvider._();

/// Every post, newest first — open to every authenticated member (RLS
/// grants open select).

final class FeedPostsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CommunityPost>>,
          List<CommunityPost>,
          FutureOr<List<CommunityPost>>
        >
    with
        $FutureModifier<List<CommunityPost>>,
        $FutureProvider<List<CommunityPost>> {
  /// Every post, newest first — open to every authenticated member (RLS
  /// grants open select).
  FeedPostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedPostsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedPostsHash();

  @$internal
  @override
  $FutureProviderElement<List<CommunityPost>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CommunityPost>> create(Ref ref) {
    return feedPosts(ref);
  }
}

String _$feedPostsHash() => r'caa2e03f61e1fbfdfaec5dd2a33142c02a423715';
