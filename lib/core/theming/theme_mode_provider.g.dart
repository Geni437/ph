// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_mode_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Persists the user's [ThemeMode] choice (system/light/dark) across app
/// launches. Defaults to [ThemeMode.light] until a preference is saved —
/// the Awaken City Church rebrand is light-by-default; dark is an opt-in
/// toggle, not the primary look.

@ProviderFor(AppThemeMode)
final appThemeModeProvider = AppThemeModeProvider._();

/// Persists the user's [ThemeMode] choice (system/light/dark) across app
/// launches. Defaults to [ThemeMode.light] until a preference is saved —
/// the Awaken City Church rebrand is light-by-default; dark is an opt-in
/// toggle, not the primary look.
final class AppThemeModeProvider
    extends $NotifierProvider<AppThemeMode, ThemeMode> {
  /// Persists the user's [ThemeMode] choice (system/light/dark) across app
  /// launches. Defaults to [ThemeMode.light] until a preference is saved —
  /// the Awaken City Church rebrand is light-by-default; dark is an opt-in
  /// toggle, not the primary look.
  AppThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeModeHash();

  @$internal
  @override
  AppThemeMode create() => AppThemeMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$appThemeModeHash() => r'99835409ef0dd0edecbdb15009917fbdfdb740ea';

/// Persists the user's [ThemeMode] choice (system/light/dark) across app
/// launches. Defaults to [ThemeMode.light] until a preference is saved —
/// the Awaken City Church rebrand is light-by-default; dark is an opt-in
/// toggle, not the primary look.

abstract class _$AppThemeMode extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
