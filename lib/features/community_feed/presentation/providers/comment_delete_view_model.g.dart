// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Self-initiated or admin-moderated. Family-keyed by `(postId,
/// commentId)` -- `postId` is needed to invalidate the right comment
/// thread, not just the row being deleted.

@ProviderFor(CommentDeleteViewModel)
final commentDeleteViewModelProvider = CommentDeleteViewModelFamily._();

/// Self-initiated or admin-moderated. Family-keyed by `(postId,
/// commentId)` -- `postId` is needed to invalidate the right comment
/// thread, not just the row being deleted.
final class CommentDeleteViewModelProvider
    extends $NotifierProvider<CommentDeleteViewModel, AsyncValue<void>> {
  /// Self-initiated or admin-moderated. Family-keyed by `(postId,
  /// commentId)` -- `postId` is needed to invalidate the right comment
  /// thread, not just the row being deleted.
  CommentDeleteViewModelProvider._({
    required CommentDeleteViewModelFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'commentDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentDeleteViewModelHash();

  @override
  String toString() {
    return r'commentDeleteViewModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  CommentDeleteViewModel create() => CommentDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentDeleteViewModelHash() =>
    r'92849b5b33affbc57e9662e80c4f8369586898df';

/// Self-initiated or admin-moderated. Family-keyed by `(postId,
/// commentId)` -- `postId` is needed to invalidate the right comment
/// thread, not just the row being deleted.

final class CommentDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CommentDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          (String, String)
        > {
  CommentDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'commentDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Self-initiated or admin-moderated. Family-keyed by `(postId,
  /// commentId)` -- `postId` is needed to invalidate the right comment
  /// thread, not just the row being deleted.

  CommentDeleteViewModelProvider call(String postId, String commentId) =>
      CommentDeleteViewModelProvider._(
        argument: (postId, commentId),
        from: this,
      );

  @override
  String toString() => r'commentDeleteViewModelProvider';
}

/// Self-initiated or admin-moderated. Family-keyed by `(postId,
/// commentId)` -- `postId` is needed to invalidate the right comment
/// thread, not just the row being deleted.

abstract class _$CommentDeleteViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as (String, String);
  String get postId => _$args.$1;
  String get commentId => _$args.$2;

  AsyncValue<void> build(String postId, String commentId);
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
    element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
