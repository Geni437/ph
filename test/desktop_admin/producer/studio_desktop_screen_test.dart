import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/producer/studio_desktop_screen.dart';
import 'package:kingdom_platform/features/live_production/data/mixer_protocol.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/studio_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// What `listLocalDevices` "finds".
  LocalCaptureDevices localFound = const LocalCaptureDevices(video: [], audio: []);

  @override
  void listLocalDevices() {
    calls.add('listLocalDevices');
    state = state.copyWith(localDevices: localFound);
  }

  @override
  void addLocalCamera({required String name, required String videoPath, String? audioId}) =>
      calls.add('addLocalCamera:$name:$videoPath:$audioId');

  @override
  void removeLocalCamera(String deviceId) => calls.add('removeLocalCamera:$deviceId');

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

  @override
  void lowerThird({required bool visible, required String title, required String subtitle, String? color}) =>
      calls.add('lowerThird:$visible:$title:$subtitle:$color');

  @override
  void title({required bool visible, required String title, required String subtitle, String? color}) =>
      calls.add('title:$visible:$title:$subtitle');

  @override
  void ticker({required bool visible, String? text, String? position, int? speed, String? color}) =>
      calls.add('ticker:$visible:$text:$position:$speed');

  @override
  void social({required bool visible, List<String>? handles, String? position, String? color}) =>
      calls.add('social:$visible:${handles?.join('|')}:$position');

  @override
  void logo({required bool visible, String? path, String? position, double? size}) =>
      calls.add('logo:$visible:$path:$position:$size');
}

StudioSession _connected({List<Map<String, dynamic>> cameras = const []}) => StudioSession(
  engine: EngineStatus.connected,
  mixer: MixerState.fromJson(stateMessage(cameras: cameras, program: 'cam-a', preview: 'cam-b')),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<_RecordingStudio> pump(
    WidgetTester tester,
    StudioSession session, {
    Size size = const Size(1600, 1000),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final studio = _RecordingStudio(session);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [studioControllerProvider.overrideWith(() => studio)],
        child: const MaterialApp(home: Scaffold(body: StudioDesktopScreen())),
      ),
    );
    await tester.pump();
    return studio;
  }

  final twoCameras = [camera('cam-a', 'Pulpit'), camera('cam-b', 'Wide shot')];

  testWidgets('renders cameras, monitors and the Go Live button from engine state', (tester) async {
    final studio = await pump(tester, _connected(cameras: twoCameras));
    expect(studio.calls, contains('start'));
    expect(find.text('Pulpit'), findsWidgets);
    expect(find.text('Wide shot'), findsWidgets);
    expect(find.text('PVW'), findsOneWidget);
    expect(find.text('PGM'), findsOneWidget);
    expect(find.text('Go live'), findsOneWidget);
    expect(find.textContaining('80%'), findsNWidgets(2));
  });

  testWidgets('clicking a camera tile previews it; CUT, AUTO and FADE send commands', (tester) async {
    final studio = await pump(tester, _connected(cameras: twoCameras));
    await tester.tap(find.text('Wide shot').last);
    await tester.tap(find.text('CUT'));
    await tester.tap(find.text('AUTO'));
    await tester.tap(find.text('FTB'));
    await tester.tap(find.text('Go live'));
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
    await tester.tap(find.widgetWithText(TextField, 'Name, e.g. Pastor John'));
    await tester.enterText(find.widgetWithText(TextField, 'Name, e.g. Pastor John'), 'Pastor 2');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(studio.calls.where((c) => c == 'cut' || c.startsWith('setPreview')), isEmpty);
  });

  testWidgets('no cameras shows how to add one', (tester) async {
    await pump(tester, _connected());
    expect(find.text('No cameras yet'), findsOneWidget);
    expect(find.text('Phone camera'), findsOneWidget);
    expect(find.text('USB / capture card'), findsOneWidget);
  });

  group('USB cameras and capture cards', () {
    testWidgets('adding one picks the device, its matching sound and a name', (tester) async {
      final studio = await pump(tester, _connected());
      studio.localFound = const LocalCaptureDevices(
        video: [
          LocalCaptureDevice(name: 'USB3 Video', id: 'video-path-1'),
          LocalCaptureDevice(name: 'Integrated Camera', id: 'video-path-2'),
        ],
        audio: [
          LocalCaptureDevice(name: 'Microphone Array (Realtek(R) Audio)', id: 'audio-1'),
          LocalCaptureDevice(name: 'Digital Audio Interface (USB3 Video)', id: 'audio-2'),
        ],
      );
      await tester.tap(find.text('USB / capture card'));
      await tester.pumpAndSettle();
      expect(find.text('Add a USB camera or capture card'), findsOneWidget);
      expect(find.text('Digital Audio Interface (USB3 Video)'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Add camera'));
      await tester.pumpAndSettle();
      expect(studio.calls, containsAllInOrder(['listLocalDevices', 'addLocalCamera:USB3 Video:video-path-1:audio-2']));
    });

    testWidgets('nothing plugged in says what to do', (tester) async {
      await pump(tester, _connected());
      await tester.tap(find.text('USB / capture card'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No camera or capture card found'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add camera'), findsOneWidget);
    });

    testWidgets('an unplugged one says so and can be removed', (tester) async {
      final studio = await pump(
        tester,
        _connected(
          cameras: [
            camera('cam-a', 'Pulpit'),
            {'deviceId': 'local-1', 'name': 'Wide', 'kind': 'local', 'connected': false, 'error': 'Not connected', 'hasAudio': true},
          ],
        ),
      );
      expect(find.text('Not connected'), findsOneWidget);
      expect(find.text('USB'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove Wide'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(studio.calls, contains('removeLocalCamera:local-1'));
    });
  });

  testWidgets('a missing engine says so, with a retry', (tester) async {
    final studio = await pump(
      tester,
      const StudioSession(engine: EngineStatus.notInstalled, engineMessage: r'Looked in: C:\x\kingdom_mixer.exe'),
    );
    expect(find.text('The mixer engine isn’t installed'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(studio.calls.where((c) => c == 'start'), hasLength(2));
  });

  group('graphics', () {
    testWidgets('has a tab for each graphic, lower third first', (tester) async {
      await pump(tester, _connected(cameras: twoCameras));
      for (final tab in ['Ticker', 'Logo', 'Lower third', 'Title', 'Social']) {
        expect(find.text(tab), findsOneWidget);
      }
      expect(find.widgetWithText(TextField, 'Name, e.g. Pastor John'), findsOneWidget);
    });

    testWidgets('shows a ticker, a title and social handles', (tester) async {
      final studio = await pump(tester, _connected(cameras: twoCameras));
      await tester.tap(find.text('Ticker'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'Prayer night Wednesday');
      await tester.tap(find.text('Fast'));
      await tester.tap(find.text('Show'));
      await tester.tap(find.text('Title'));
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Title, e.g. Welcome to Sunday Service'), 'Welcome');
      await tester.tap(find.text('Show'));
      await tester.tap(find.text('Social'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'Instagram @a, YouTube @b');
      await tester.tap(find.byTooltip('Top left'));
      await tester.tap(find.text('Show'));
      await tester.pump();
      expect(
        studio.calls,
        containsAllInOrder([
          'ticker:false:null:null:3',
          'ticker:true:Prayer night Wednesday:null:null',
          'title:true:Welcome:',
          'social:false:null:topLeft',
          'social:true:Instagram @a|YouTube @b:null',
        ]),
      );
    });

    testWidgets('a colour picked while the lower third is on air applies at once', (tester) async {
      final json = stateMessage(cameras: twoCameras, program: 'cam-a', preview: 'cam-b')
        ..['lowerThird'] = {'visible': true, 'title': 'Pastor', 'subtitle': 'Host', 'color': '#FFFFFF'};
      final studio = await pump(
        tester,
        StudioSession(engine: EngineStatus.connected, mixer: MixerState.fromJson(json)),
      );
      expect(find.text('Update'), findsOneWidget);
      await tester.tap(find.byTooltip('Gold text'));
      expect(studio.calls, contains('lowerThird:true:Pastor:Host:#E3B25C'));
    });

    testWidgets('logo: Show waits for an image; corner and size are sent', (tester) async {
      final studio = await pump(tester, _connected(cameras: twoCameras));
      await tester.tap(find.text('Logo'));
      await tester.pump();
      expect(find.text('Choose image'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Show')).onPressed, isNull);
      await tester.tap(find.byTooltip('Bottom left'));
      await tester.tap(find.text('L'));
      expect(studio.calls, containsAllInOrder(['logo:false:null:bottomLeft:null', 'logo:false:null:null:0.18']));
    });

    testWidgets('every tab fits a 1366-wide window', (tester) async {
      await pump(tester, _connected(cameras: twoCameras), size: const Size(1366, 768));
      for (final tab in ['Ticker', 'Logo', 'Lower third', 'Title', 'Social']) {
        await tester.tap(find.text(tab));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  });
}
