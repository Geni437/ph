// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deep_link_handler.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Catches `kingdomplatform://reset-callback` and navigates to
/// `ResetPasswordScreen`. Supabase's SDK has already exchanged the
/// recovery token embedded in the link for a temporary session by the
/// time this fires (it listens independently via `onAuthStateChange`) —
/// this handler's only job is navigation, not session exchange.
///
/// Kept alive and started once via `ref.watch(deepLinkHandlerProvider)` in
/// `app.dart` — watched-but-unused is the correct Riverpod idiom for
/// "start this and keep it running."

@ProviderFor(DeepLinkHandler)
final deepLinkHandlerProvider = DeepLinkHandlerProvider._();

/// Catches `kingdomplatform://reset-callback` and navigates to
/// `ResetPasswordScreen`. Supabase's SDK has already exchanged the
/// recovery token embedded in the link for a temporary session by the
/// time this fires (it listens independently via `onAuthStateChange`) —
/// this handler's only job is navigation, not session exchange.
///
/// Kept alive and started once via `ref.watch(deepLinkHandlerProvider)` in
/// `app.dart` — watched-but-unused is the correct Riverpod idiom for
/// "start this and keep it running."
final class DeepLinkHandlerProvider
    extends $NotifierProvider<DeepLinkHandler, void> {
  /// Catches `kingdomplatform://reset-callback` and navigates to
  /// `ResetPasswordScreen`. Supabase's SDK has already exchanged the
  /// recovery token embedded in the link for a temporary session by the
  /// time this fires (it listens independently via `onAuthStateChange`) —
  /// this handler's only job is navigation, not session exchange.
  ///
  /// Kept alive and started once via `ref.watch(deepLinkHandlerProvider)` in
  /// `app.dart` — watched-but-unused is the correct Riverpod idiom for
  /// "start this and keep it running."
  DeepLinkHandlerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deepLinkHandlerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deepLinkHandlerHash();

  @$internal
  @override
  DeepLinkHandler create() => DeepLinkHandler();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$deepLinkHandlerHash() => r'249cbaf807a0a6ec2b3f0b782ab67b9ec200cdb0';

/// Catches `kingdomplatform://reset-callback` and navigates to
/// `ResetPasswordScreen`. Supabase's SDK has already exchanged the
/// recovery token embedded in the link for a temporary session by the
/// time this fires (it listens independently via `onAuthStateChange`) —
/// this handler's only job is navigation, not session exchange.
///
/// Kept alive and started once via `ref.watch(deepLinkHandlerProvider)` in
/// `app.dart` — watched-but-unused is the correct Riverpod idiom for
/// "start this and keep it running."

abstract class _$DeepLinkHandler extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
