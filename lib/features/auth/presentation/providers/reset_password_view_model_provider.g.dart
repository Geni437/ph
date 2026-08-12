// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_password_view_model_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ResetPasswordViewModel)
final resetPasswordViewModelProvider = ResetPasswordViewModelProvider._();

final class ResetPasswordViewModelProvider
    extends $NotifierProvider<ResetPasswordViewModel, AsyncValue<void>> {
  ResetPasswordViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resetPasswordViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resetPasswordViewModelHash();

  @$internal
  @override
  ResetPasswordViewModel create() => ResetPasswordViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$resetPasswordViewModelHash() =>
    r'2a1381678af338000a28ad0a46026b1113b277d5';

abstract class _$ResetPasswordViewModel extends $Notifier<AsyncValue<void>> {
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
