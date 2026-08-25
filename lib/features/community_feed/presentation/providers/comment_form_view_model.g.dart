// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Adding a comment to one post — family-keyed by `postId` so composing
/// on one post's thread doesn't disable another's.

@ProviderFor(CommentFormViewModel)
final commentFormViewModelProvider = CommentFormViewModelFamily._();

/// Adding a comment to one post — family-keyed by `postId` so composing
/// on one post's thread doesn't disable another's.
final class CommentFormViewModelProvider
    extends $NotifierProvider<CommentFormViewModel, AsyncValue<void>> {
  /// Adding a comment to one post — family-keyed by `postId` so composing
  /// on one post's thread doesn't disable another's.
  CommentFormViewModelProvider._({
    required CommentFormViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'commentFormViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentFormViewModelHash();

  @override
  String toString() {
    return r'commentFormViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CommentFormViewModel create() => CommentFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentFormViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentFormViewModelHash() =>
    r'bece44a63ecbc2de87e1094fe6ec7a0b7c86e305';

/// Adding a comment to one post — family-keyed by `postId` so composing
/// on one post's thread doesn't disable another's.

final class CommentFormViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CommentFormViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CommentFormViewModelFamily._()
    : super(
        retry: null,
        name: r'commentFormViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Adding a comment to one post — family-keyed by `postId` so composing
  /// on one post's thread doesn't disable another's.

  CommentFormViewModelProvider call(String postId) =>
      CommentFormViewModelProvider._(argument: postId, from: this);

  @override
  String toString() => r'commentFormViewModelProvider';
}

/// Adding a comment to one post — family-keyed by `postId` so composing
/// on one post's thread doesn't disable another's.

abstract class _$CommentFormViewModel extends $Notifier<AsyncValue<void>> {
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
