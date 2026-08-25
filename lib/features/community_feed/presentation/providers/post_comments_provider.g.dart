// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_comments_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every comment on one post, oldest first — family-keyed by `postId`.

@ProviderFor(postComments)
final postCommentsProvider = PostCommentsFamily._();

/// Every comment on one post, oldest first — family-keyed by `postId`.

final class PostCommentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CommunityComment>>,
          List<CommunityComment>,
          FutureOr<List<CommunityComment>>
        >
    with
        $FutureModifier<List<CommunityComment>>,
        $FutureProvider<List<CommunityComment>> {
  /// Every comment on one post, oldest first — family-keyed by `postId`.
  PostCommentsProvider._({
    required PostCommentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'postCommentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$postCommentsHash();

  @override
  String toString() {
    return r'postCommentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CommunityComment>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CommunityComment>> create(Ref ref) {
    final argument = this.argument as String;
    return postComments(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PostCommentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$postCommentsHash() => r'f89b2a07189e7cbf5293de8b0b414e416e57180b';

/// Every comment on one post, oldest first — family-keyed by `postId`.

final class PostCommentsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CommunityComment>>, String> {
  PostCommentsFamily._()
    : super(
        retry: null,
        name: r'postCommentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every comment on one post, oldest first — family-keyed by `postId`.

  PostCommentsProvider call(String postId) =>
      PostCommentsProvider._(argument: postId, from: this);

  @override
  String toString() => r'postCommentsProvider';
}
