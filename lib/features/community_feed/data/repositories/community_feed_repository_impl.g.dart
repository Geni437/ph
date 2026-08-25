// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_feed_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(communityFeedRepository)
final communityFeedRepositoryProvider = CommunityFeedRepositoryProvider._();

final class CommunityFeedRepositoryProvider
    extends
        $FunctionalProvider<
          CommunityFeedRepository,
          CommunityFeedRepository,
          CommunityFeedRepository
        >
    with $Provider<CommunityFeedRepository> {
  CommunityFeedRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'communityFeedRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$communityFeedRepositoryHash();

  @$internal
  @override
  $ProviderElement<CommunityFeedRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CommunityFeedRepository create(Ref ref) {
    return communityFeedRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CommunityFeedRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CommunityFeedRepository>(value),
    );
  }
}

String _$communityFeedRepositoryHash() =>
    r'29e164bb99cc03cf129efd35016953118440292e';
