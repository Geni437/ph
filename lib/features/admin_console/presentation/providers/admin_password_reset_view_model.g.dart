// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_password_reset_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by user id, same "one row's own loading state"
/// reasoning `UserRoleViewModel` documents. Reuses the exact same
/// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
/// Password" screen calls — sending a reset email needs no elevated
/// privileges (it's the same public flow anyone can trigger for any
/// email), so no new Edge Function or admin API call is needed here.

@ProviderFor(AdminPasswordResetViewModel)
final adminPasswordResetViewModelProvider =
    AdminPasswordResetViewModelFamily._();

/// Family-keyed by user id, same "one row's own loading state"
/// reasoning `UserRoleViewModel` documents. Reuses the exact same
/// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
/// Password" screen calls — sending a reset email needs no elevated
/// privileges (it's the same public flow anyone can trigger for any
/// email), so no new Edge Function or admin API call is needed here.
final class AdminPasswordResetViewModelProvider
    extends $NotifierProvider<AdminPasswordResetViewModel, AsyncValue<void>> {
  /// Family-keyed by user id, same "one row's own loading state"
  /// reasoning `UserRoleViewModel` documents. Reuses the exact same
  /// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
  /// Password" screen calls — sending a reset email needs no elevated
  /// privileges (it's the same public flow anyone can trigger for any
  /// email), so no new Edge Function or admin API call is needed here.
  AdminPasswordResetViewModelProvider._({
    required AdminPasswordResetViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'adminPasswordResetViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminPasswordResetViewModelHash();

  @override
  String toString() {
    return r'adminPasswordResetViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AdminPasswordResetViewModel create() => AdminPasswordResetViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AdminPasswordResetViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminPasswordResetViewModelHash() =>
    r'd9c230e1b769be7e667087806c42a31ca189549e';

/// Family-keyed by user id, same "one row's own loading state"
/// reasoning `UserRoleViewModel` documents. Reuses the exact same
/// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
/// Password" screen calls — sending a reset email needs no elevated
/// privileges (it's the same public flow anyone can trigger for any
/// email), so no new Edge Function or admin API call is needed here.

final class AdminPasswordResetViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          AdminPasswordResetViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  AdminPasswordResetViewModelFamily._()
    : super(
        retry: null,
        name: r'adminPasswordResetViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by user id, same "one row's own loading state"
  /// reasoning `UserRoleViewModel` documents. Reuses the exact same
  /// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
  /// Password" screen calls — sending a reset email needs no elevated
  /// privileges (it's the same public flow anyone can trigger for any
  /// email), so no new Edge Function or admin API call is needed here.

  AdminPasswordResetViewModelProvider call(String userId) =>
      AdminPasswordResetViewModelProvider._(argument: userId, from: this);

  @override
  String toString() => r'adminPasswordResetViewModelProvider';
}

/// Family-keyed by user id, same "one row's own loading state"
/// reasoning `UserRoleViewModel` documents. Reuses the exact same
/// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
/// Password" screen calls — sending a reset email needs no elevated
/// privileges (it's the same public flow anyone can trigger for any
/// email), so no new Edge Function or admin API call is needed here.

abstract class _$AdminPasswordResetViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get userId => _$args;

  AsyncValue<void> build(String userId);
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
