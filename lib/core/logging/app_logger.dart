import 'dart:developer' as developer;

/// Thin wrapper over `dart:developer`'s `log` so call sites don't reach
/// for `print` (which `very_good_analysis` flags, and which is stripped in
/// release builds anyway). No PII should ever be passed to these methods.
abstract final class AppLogger {
  static const String _name = 'KingdomPlatform';

  static void debug(String message) {
    developer.log(message, name: _name, level: 500);
  }

  static void info(String message) {
    developer.log(message, name: _name, level: 800);
  }

  static void warning(String message) {
    developer.log(message, name: _name, level: 900);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(
      message,
      name: _name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
