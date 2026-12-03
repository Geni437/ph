import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/radio_mic_controller.dart';

void main() {
  const RadioInput fallback = RadioInput(name: 'Default Audio Capture Device', id: 'default');
  const RadioInput steam = RadioInput(name: 'Microphone (Steam Streaming Microphone)', id: 'steam');
  const RadioInput realtek = RadioInput(name: 'Microphone Array (Realtek(R) Audio)', id: 'realtek');

  test('a real microphone is offered before a virtual one listed first', () {
    expect(RadioMicController.defaultInput(const [fallback, steam, realtek]), realtek);
  });

  test("with only virtual inputs, Windows' default input is offered", () {
    expect(RadioMicController.defaultInput(const [steam, fallback]), fallback);
  });

  test('no inputs, nothing offered', () {
    expect(RadioMicController.defaultInput(const []), isNull);
  });
}
