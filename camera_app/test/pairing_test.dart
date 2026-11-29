import 'package:awaken_camera/pairing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts the Studio QR address', () {
    expect(validatePairingUrl('ws://192.168.178.68:9000/camera?token=abc123'), isNull);
    expect(validatePairingUrl('  wss://ingest.example.org/camera?token=abc  '), isNull);
  });

  test('rejects anything else with a reason', () {
    expect(validatePairingUrl('https://192.168.178.68:9000/camera?token=a'), isNotNull);
    expect(validatePairingUrl('ws://192.168.178.68:9000/?token=a'), isNotNull);
    expect(validatePairingUrl('ws://192.168.178.68:9000/camera'), isNotNull);
    expect(validatePairingUrl('ws://192.168.178.68:9000/camera?token='), isNotNull);
    expect(validatePairingUrl('hello'), isNotNull);
  });
}
