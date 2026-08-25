// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_like_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A true like/unlike toggle — family-keyed by `postId` so one post's
/// button doesn't freeze every other post's in the feed list.

@ProviderFor(PostLikeViewModel)
final postLikeViewModelProvider = PostLikeViewModelFamily._();

/// A true like/unlike toggle — family-keyed by `postId` so one post's
/// button doesn't freeze every other post's in the feed list.
final class PostLikeViewModelProvider
    extends $NotifierProvider<PostLikeViewModel, AsyncValue<void>> {
  /// A true like/unlike toggle — family-keyed by `postId` so one post's
  /// button doesn't freeze every other post's in the feed list.
  PostLikeViewModelProvider._({
    required PostLikeViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'postLikeViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$postLikeViewModelHash();

  @override
  String toString() {
    return r'postLikeViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PostLikeViewModel create() => PostLikeViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PostLikeViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$postLikeViewModelHash() => r'3fc4813f48b7648efa4deb8d79a2333e7d359be2';

/// A true like/unlike toggle — family-keyed by `postId` so one post's
/// button doesn't freeze every other post's in the feed list.

final class PostLikeViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          PostLikeViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  PostLikeViewModelFamily._()
    : super(
        retry: null,
        name: r'postLikeViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A true like/unlike toggle — family-keyed by `postId` so one post's
  /// button doesn't freeze every other post's in the feed list.

  PostLikeViewModelProvider call(String postId) =>
      PostLikeViewModelProvider._(argument: postId, from: this);

  @override
  String toString() => r'postLikeViewModelProvider';
}

/// A true like/unlike toggle — family-keyed by `postId` so one post's
/// button doesn't freeze every other post's in the feed list.

abstract class _$PostLikeViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get postId => _$args;

  AsyncValue<void> build(String postId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
