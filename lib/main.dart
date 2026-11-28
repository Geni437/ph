import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Dart-side equivalent of Android's `enableEdgeToEdge()` -- Android 15
  // (API 35+) enforces edge-to-edge display by default, so this makes
  // that explicit rather than relying on the platform default.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  runApp(const ProviderScope(child: KingdomPlatformApp()));
}
