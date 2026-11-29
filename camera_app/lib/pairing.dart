import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Checks a pairing address from the Studio's QR code (mixer/PROTOCOL.md §1):
/// `ws://<laptop-ip>:9000/camera?token=<token>`. Returns an error to show, or
/// null when it's usable.
String? validatePairingUrl(String raw) {
  final Uri? uri = Uri.tryParse(raw.trim());
  if (uri == null || (uri.scheme != 'ws' && uri.scheme != 'wss') || uri.host.isEmpty) {
    return 'That isn\'t a mixer address. It should start with ws:// (scan the QR code in the Studio).';
  }
  if (uri.path != '/camera') {
    return 'This address is missing /camera. Scan the QR code in the Studio again.';
  }
  final String? token = uri.queryParameters['token'];
  if (token == null || token.isEmpty) {
    return 'This address has no pairing token. Scan the QR code in the Studio again.';
  }
  return null;
}

/// The camera's saved pairing and identity.
class CameraSettings {
  CameraSettings._(this._prefs);

  static const _urlKey = 'pairedUrl';
  static const _nameKey = 'cameraName';
  static const _deviceIdKey = 'deviceId';

  final SharedPreferences _prefs;

  static Future<CameraSettings> load() async {
    final settings = CameraSettings._(await SharedPreferences.getInstance());
    if (settings.deviceId.isEmpty) {
      // Stable per install, so the mixer recognises this phone across reconnects.
      final Random random = Random.secure();
      final String id = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      await settings._prefs.setString(_deviceIdKey, id);
    }
    return settings;
  }

  String get deviceId => _prefs.getString(_deviceIdKey) ?? '';
  String? get pairedUrl => _prefs.getString(_urlKey);
  String get name => _prefs.getString(_nameKey) ?? 'Camera';

  Future<void> savePairing(String url, String name) async {
    await _prefs.setString(_urlKey, url.trim());
    await _prefs.setString(_nameKey, name.trim().isEmpty ? 'Camera' : name.trim());
  }

  Future<void> forgetPairing() => _prefs.remove(_urlKey);
}
