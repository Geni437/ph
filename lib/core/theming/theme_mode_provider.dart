import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_mode_provider.g.dart';

const String _themeModePrefsKey = 'kingdom_platform.theme_mode';

/// Persists the user's [ThemeMode] choice (system/light/dark) across app
/// launches. Defaults to [ThemeMode.system] until a preference is saved.
@riverpod
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    unawaited(_restore());
    return ThemeMode.system;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final String? stored = prefs.getString(_themeModePrefsKey);
    final ThemeMode? restored = ThemeMode.values.where(
      (mode) => mode.name == stored,
    ).firstOrNull;
    if (restored != null) {
      state = restored;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModePrefsKey, mode.name);
  }

  Future<void> toggleLightDark() {
    final ThemeMode next = state == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    return setThemeMode(next);
  }
}
