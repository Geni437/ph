// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Composing a new post. A one-shot, non-family provider — only one
/// composer is on screen at a time.

@ProviderFor(PostFormViewModel)
final postFormViewModelProvider = PostFormViewModelProvider._();

/// Composing a new post. A one-shot, non-family provider — only one
/// composer is on screen at a time.
final class PostFormViewModelProvider
    extends $NotifierProvider<PostFormViewModel, AsyncValue<void>> {
  /// Composing a new post. A one-shot, non-family provider — only one
  /// composer is on screen at a time.
  PostFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'postFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$postFormViewModelHash();

  @$internal
  @override
  PostFormViewModel create() => PostFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$postFormViewModelHash() => r'49c42a8cb4ccd02a930f58290149e51e48ee3a53';

/// Composing a new post. A one-shot, non-family provider — only one
/// composer is on screen at a time.

abstract class _$PostFormViewModel extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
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
    element.handleCreate(ref, build);
  }
}
