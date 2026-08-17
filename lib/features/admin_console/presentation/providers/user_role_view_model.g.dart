// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_role_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by user id, so one row's role change can show a loading
/// state without freezing every other row's toggle too.

@ProviderFor(UserRoleViewModel)
final userRoleViewModelProvider = UserRoleViewModelFamily._();

/// Family-keyed by user id, so one row's role change can show a loading
/// state without freezing every other row's toggle too.
final class UserRoleViewModelProvider
    extends $NotifierProvider<UserRoleViewModel, AsyncValue<void>> {
  /// Family-keyed by user id, so one row's role change can show a loading
  /// state without freezing every other row's toggle too.
  UserRoleViewModelProvider._({
    required UserRoleViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'userRoleViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userRoleViewModelHash();

  @override
  String toString() {
    return r'userRoleViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  UserRoleViewModel create() => UserRoleViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UserRoleViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userRoleViewModelHash() => r'a1b2124941b49ba2a712ac561120691357637917';

/// Family-keyed by user id, so one row's role change can show a loading
/// state without freezing every other row's toggle too.

final class UserRoleViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          UserRoleViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  UserRoleViewModelFamily._()
    : super(
        retry: null,
        name: r'userRoleViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by user id, so one row's role change can show a loading
  /// state without freezing every other row's toggle too.

  UserRoleViewModelProvider call(String userId) =>
      UserRoleViewModelProvider._(argument: userId, from: this);

  @override
  String toString() => r'userRoleViewModelProvider';
}

/// Family-keyed by user id, so one row's role change can show a loading
/// state without freezing every other row's toggle too.

abstract class _$UserRoleViewModel extends $Notifier<AsyncValue<void>> {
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
