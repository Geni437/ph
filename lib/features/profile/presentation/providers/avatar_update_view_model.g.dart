// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_update_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Uploads a newly-picked profile photo and points `profiles.avatar_url`
/// at it. Unlike registration's best-effort upload (the account is
/// already created there, so a failure shouldn't block sign-up), a
/// failure here is a real, surfaced error — the member explicitly asked
/// to change their photo.

@ProviderFor(AvatarUpdateViewModel)
final avatarUpdateViewModelProvider = AvatarUpdateViewModelProvider._();

/// Uploads a newly-picked profile photo and points `profiles.avatar_url`
/// at it. Unlike registration's best-effort upload (the account is
/// already created there, so a failure shouldn't block sign-up), a
/// failure here is a real, surfaced error — the member explicitly asked
/// to change their photo.
final class AvatarUpdateViewModelProvider
    extends $NotifierProvider<AvatarUpdateViewModel, AsyncValue<void>> {
  /// Uploads a newly-picked profile photo and points `profiles.avatar_url`
  /// at it. Unlike registration's best-effort upload (the account is
  /// already created there, so a failure shouldn't block sign-up), a
  /// failure here is a real, surfaced error — the member explicitly asked
  /// to change their photo.
  AvatarUpdateViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarUpdateViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarUpdateViewModelHash();

  @$internal
  @override
  AvatarUpdateViewModel create() => AvatarUpdateViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$avatarUpdateViewModelHash() =>
    r'915261bf13b6520a758bd68a7713091226437436';

/// Uploads a newly-picked profile photo and points `profiles.avatar_url`
/// at it. Unlike registration's best-effort upload (the account is
/// already created there, so a failure shouldn't block sign-up), a
/// failure here is a real, surfaced error — the member explicitly asked
/// to change their photo.

abstract class _$AvatarUpdateViewModel extends $Notifier<AsyncValue<void>> {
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
