import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/producer/studio_desktop_screen.dart';
import 'package:kingdom_platform/features/live_production/data/mixer_protocol.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/studio_controller.dart';

import '../../features/live_production/support/fake_mixer_engine.dart';

/// Stands in for the real controller: a fixed session, recording what the UI asks for.
class _RecordingStudio extends StudioController {
  _RecordingStudio(this.initial);

  final StudioSession initial;
  final List<String> calls = [];

  @override
  StudioSession build() => initial;

  @override
  Future<void> start() async => calls.add('start');

  @override
  void setPreview(String deviceId) => calls.add('setPreview:$deviceId');

  @override
  void cut() => calls.add('cut');

  @override
  void auto({int durationMs = 800}) => calls.add('auto:$durationMs');

  @override
  void fadeToBlack({required bool on}) => calls.add('fadeToBlack:$on');

  @override
  Future<void> goLive() async => calls.add('goLive');
}

StudioSession _connected({List<Map<String, dynamic>> cameras = const []}) => StudioSession(
      engine: EngineStatus.connected,
      mixer: MixerState.fromJson(stateMessage(cameras: cameras, program: 'cam-a', preview: 'cam-b')),
    );

void main() {
  Future<_RecordingStudio> pump(WidgetTester tester, StudioSession session) async {
    tester.view
      ..physicalSize = const Size(1600, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final studio = _RecordingStudio(session);
    await tester.pumpWidget(ProviderScope(
      overrides: [studioControllerProvider.overrideWith(() => studio)],
      child: const MaterialApp(home: Scaffold(body: StudioDesktopScreen())),
    ));
    await tester.pump();
    return studio;
  }

  final twoCameras = [camera('cam-a', 'Pulpit'), camera('cam-b', 'Wide shot')];

  testWidgets('renders cameras, monitors and the Go Live button from engine state', (tester) async {
    final studio = await pump(tester, _connected(cameras: twoCameras));
    expect(studio.calls, contains('start'));
    expect(find.text('Pulpit'), findsWidgets);
    expect(find.text('Wide shot'), findsWidgets);
    expect(find.text('PREVIEW'), findsOneWidget);
    expect(find.text('PROGRAM'), findsOneWidget);
    expect(find.text('GO LIVE'), findsOneWidget);
    expect(find.textContaining('80%'), findsNWidgets(2));
  });

  testWidgets('clicking a camera tile previews it; CUT, AUTO and FADE send commands', (tester) async {
    final studio = await pump(tester, _connected(cameras: twoCameras));
    await tester.tap(find.text('Wide shot').last);
    await tester.tap(find.text('CUT'));
    await tester.tap(find.text('AUTO'));
    await tester.tap(find.text('FADE TO BLACK'));
    await tester.tap(find.text('GO LIVE'));
    await tester.pump();
    expect(studio.calls, containsAllInOrder(['setPreview:cam-b', 'cut', 'auto:800', 'fadeToBlack:true', 'goLive']));
  });

  testWidgets('keyboard: space cuts, enter autos, digits preview that camera', (tester) async {
    final studio = await pump(tester, _connected(cameras: twoCameras));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpad1);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit9); // no 9th camera: ignored
    expect(studio.calls.skip(1), ['cut', 'auto:800', 'setPreview:cam-b', 'setPreview:cam-a']);
  });

  testWidgets('typing a lower-third does not trigger shortcuts', (tester) async {
    final studio = await pump(tester, _connected(cameras: twoCameras));
    await tester.tap(find.widgetWithText(TextField, 'Title, e.g. Pastor John'));
    await tester.enterText(find.widgetWithText(TextField, 'Title, e.g. Pastor John'), 'Pastor 2');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(studio.calls.where((c) => c == 'cut' || c.startsWith('setPreview')), isEmpty);
  });

  testWidgets('no cameras shows how to add one', (tester) async {
    await pump(tester, _connected());
    expect(find.text('No cameras yet'), findsOneWidget);
    expect(find.text('Add camera'), findsOneWidget);
  });

  testWidgets('a missing engine says so, with a retry', (tester) async {
    final studio = await pump(
      tester,
      const StudioSession(engine: EngineStatus.notInstalled, engineMessage: r'Looked in: C:\x\kingdom_mixer.exe'),
    );
    expect(find.text('Mixer engine not installed'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(studio.calls.where((c) => c == 'start'), hasLength(2));
  });
}
