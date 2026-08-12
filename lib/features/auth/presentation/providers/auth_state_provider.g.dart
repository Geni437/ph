// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single source of truth routing reacts to. `keepAlive` so the
/// subscription (and therefore session-restore state) survives across
/// screen navigation rather than being torn down and re-subscribed.

@ProviderFor(authStateChanges)
final authStateChangesProvider = AuthStateChangesProvider._();

/// The single source of truth routing reacts to. `keepAlive` so the
/// subscription (and therefore session-restore state) survives across
/// screen navigation rather than being torn down and re-subscribed.

final class AuthStateChangesProvider
    extends
        $FunctionalProvider<
          AsyncValue<AuthStatus>,
          AuthStatus,
          Stream<AuthStatus>
        >
    with $FutureModifier<AuthStatus>, $StreamProvider<AuthStatus> {
  /// The single source of truth routing reacts to. `keepAlive` so the
  /// subscription (and therefore session-restore state) survives across
  /// screen navigation rather than being torn down and re-subscribed.
  AuthStateChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateChangesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateChangesHash();

  @$internal
  @override
  $StreamProviderElement<AuthStatus> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthStatus> create(Ref ref) {
    return authStateChanges(ref);
  }
}

String _$authStateChangesHash() => r'c1446f4cc5f97a53a8cb92142fde2f76e8f056ad';
