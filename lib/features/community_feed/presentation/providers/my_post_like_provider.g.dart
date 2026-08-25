// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_post_like_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the signed-in user has already liked this post — family-keyed
/// by `(postId, userId)`, same shape as prayer_wall's `myReactionProvider`.

@ProviderFor(myPostLike)
final myPostLikeProvider = MyPostLikeFamily._();

/// Whether the signed-in user has already liked this post — family-keyed
/// by `(postId, userId)`, same shape as prayer_wall's `myReactionProvider`.

final class MyPostLikeProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the signed-in user has already liked this post — family-keyed
  /// by `(postId, userId)`, same shape as prayer_wall's `myReactionProvider`.
  MyPostLikeProvider._({
    required MyPostLikeFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'myPostLikeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myPostLikeHash();

  @override
  String toString() {
    return r'myPostLikeProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as (String, String);
    return myPostLike(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MyPostLikeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myPostLikeHash() => r'e63a08a4a81f9b35a34787af8713aa11a08d3be7';

/// Whether the signed-in user has already liked this post — family-keyed
/// by `(postId, userId)`, same shape as prayer_wall's `myReactionProvider`.

final class MyPostLikeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, (String, String)> {
  MyPostLikeFamily._()
    : super(
        retry: null,
        name: r'myPostLikeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the signed-in user has already liked this post — family-keyed
  /// by `(postId, userId)`, same shape as prayer_wall's `myReactionProvider`.

  MyPostLikeProvider call(String postId, String userId) =>
      MyPostLikeProvider._(argument: (postId, userId), from: this);

  @override
  String toString() => r'myPostLikeProvider';
}
