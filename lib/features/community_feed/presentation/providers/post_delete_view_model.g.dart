// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Self-initiated or admin-moderated (RLS is the only enforcement).
/// Family-keyed by `postId`.

@ProviderFor(PostDeleteViewModel)
final postDeleteViewModelProvider = PostDeleteViewModelFamily._();

/// Self-initiated or admin-moderated (RLS is the only enforcement).
/// Family-keyed by `postId`.
final class PostDeleteViewModelProvider
    extends $NotifierProvider<PostDeleteViewModel, AsyncValue<void>> {
  /// Self-initiated or admin-moderated (RLS is the only enforcement).
  /// Family-keyed by `postId`.
  PostDeleteViewModelProvider._({
    required PostDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'postDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$postDeleteViewModelHash();

  @override
  String toString() {
    return r'postDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PostDeleteViewModel create() => PostDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PostDeleteViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$postDeleteViewModelHash() =>
    r'f45b0d4209a71ac831a57a6ebb86f122abe7a732';

/// Self-initiated or admin-moderated (RLS is the only enforcement).
/// Family-keyed by `postId`.

final class PostDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          PostDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  PostDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'postDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Self-initiated or admin-moderated (RLS is the only enforcement).
  /// Family-keyed by `postId`.

  PostDeleteViewModelProvider call(String postId) =>
      PostDeleteViewModelProvider._(argument: postId, from: this);

  @override
  String toString() => r'postDeleteViewModelProvider';
}

/// Self-initiated or admin-moderated (RLS is the only enforcement).
/// Family-keyed by `postId`.

abstract class _$PostDeleteViewModel extends $Notifier<AsyncValue<void>> {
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
