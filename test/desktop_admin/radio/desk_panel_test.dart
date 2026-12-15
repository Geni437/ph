import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/radio/desk/desk_panel.dart';
import 'package:kingdom_platform/desktop_admin/modules/radio/radio_desktop_screen.dart';
import 'package:kingdom_platform/desktop_admin/widgets/control_room_theme.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/radio_mic_controller.dart';
import 'package:kingdom_platform/features/radio_desk/data/radio_desk_protocol.dart';
import 'package:kingdom_platform/features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The desk as the screen sees it, recording what the presenter does.
class FakeDesk extends RadioDeskController {
  FakeDesk(this.initial);

  final RadioDeskState initial;
  final List<String> calls = [];
  final List<(String, Map<String, dynamic>)> patches = [];
  final StreamController<DeskMeters> metersOut = StreamController.broadcast();

  @override
  RadioDeskState build() => initial;

  @override
  Stream<DeskMeters> get meters => metersOut.stream;

  @override
  Future<bool> get ready async => initial.engineRunning;

  @override
  Future<void> refreshDevices() async => calls.add('refreshDevices');

  @override
  Future<void> updateStrip(String id, StripSettingsPatch patch) async => patches.add((id, patch.toJson()));

  @override
  Future<String?> addInput(DeskInput input, ChannelPickChoice pick, DeskPreset preset) async {
    calls.add('addInput:${input.id}:${pick.toJson()}:${preset.name}');
    return 's9';
  }

  @override
  Future<String?> addPlayer() async {
    calls.add('addPlayer');
    return 's8';
  }

  @override
  Future<void> removeStrip(String id) async => calls.add('remove:$id');

  @override
  Future<void> setMaster(double db) async => calls.add('master:$db');

  @override
  Future<void> setEffects(double reverb, int echoMs) async => calls.add('effects:$reverb:$echoMs');

  @override
  Future<void> setMonitor(String? deviceId) async => calls.add('monitor:$deviceId');

  @override
  Future<void> playerPlay(String id) async => calls.add('play:$id');

  @override
  Future<void> playerPause(String id) async => calls.add('pause:$id');

  @override
  Future<void> playerLoop(String id, {required bool loop}) async => calls.add('loop:$id:$loop');

  @override
  Future<void> playOnDesk(MediaServerItem item, {bool loop = false}) async => calls.add('playOnDesk:${item.id}');

  @override
  Future<void> fireCart(MediaServerItem item) async => calls.add('cart:${item.id}');

  @override
  Future<void> cartStop() async => calls.add('cartStop');
}

const DeskStrip _mic1 = DeskStrip(
  id: 's1',
  name: 'Mic 1',
  deviceId: 'umc',
  channels: ChannelPickChoice.mono(0),
  settings: StripSettings(gateDb: -50, eq: [1, 0, 0, 2]),
);
const DeskStrip _mic2 = DeskStrip(
  id: 's2',
  name: 'Mic 2',
  deviceId: 'umc',
  channels: ChannelPickChoice.mono(1),
  settings: StripSettings(gateDb: -50, eq: [1, 0, 0, 2]),
  status: DeskStripStatus.disconnected,
  error: "the input isn't plugged in",
);
const DeskStrip _mixer = DeskStrip(
  id: 's3',
  name: 'Mixer L/R',
  deviceId: 'umc',
  settings: StripSettings(preset: DeskPreset.mixerMainMix, gateDb: -60, comp: 0.25),
);
const DeskStrip _player = DeskStrip(
  id: 's4',
  name: 'Player',
  settings: StripSettings(preset: DeskPreset.music, highpass: false, denoise: false, comp: 0, duck: true),
  player: DeskPlayer(title: 'Way Maker', positionS: 74, durationS: 302, playing: true, loop: true),
);

const RadioDeskState _running = RadioDeskState(
  engineRunning: true,
  strips: [_mic1, _mic2, _mixer, _player],
  master: DeskMaster(db: -2),
  monitor: DeskMonitor(deviceId: 'hp', status: DeskMonitorStatus.ok),
  inputs: [
    DeskInput(id: 'steam', name: 'Microphone (Steam Streaming Microphone)', isVirtual: true),
    DeskInput(id: 'umc', name: 'IN 1-4 (BEHRINGER UMC404HD 192k)', channels: 4),
    DeskInput(id: 'realtek', name: 'Microphone Array (Realtek(R) Audio)'),
  ],
  outputs: [DeskOutput(id: 'hp', name: 'Headphones (USB Audio)')],
);

class _FakeMediaServer extends MediaServerRemoteDataSource {
  _FakeMediaServer() : super(Dio());

  final List<String> calls = [];
  bool live = false;

  @override
  Future<RadioNow> getRadioNow() async => RadioNow(
    kind: RadioOnAirKind.rotation,
    title: 'Way Maker',
    followStudio: false,
    startedAt: DateTime.now().subtract(const Duration(minutes: 2)),
    nextTitle: 'Goodness of God',
  );

  @override
  Future<List<RadioQueueEntry>> listRadioQueue() async => const [];

  @override
  Future<List<RadioScheduleEntry>> listRadioSchedule() async => const [];

  @override
  Future<List<MediaServerItem>> listMediaItems() async => const [
    MediaServerItem(id: 't1', title: 'Way Maker', contentType: 'radio_track', status: 'ready', durationSeconds: 302),
    MediaServerItem(
      id: 't2',
      title: 'Sunday sermon: Faith that moves',
      contentType: 'radio_track',
      status: 'ready',
      durationSeconds: 2460,
    ),
    MediaServerItem(id: 'j1', title: 'Station ID', contentType: 'jingle', status: 'ready', durationSeconds: 6),
  ];

  @override
  Future<({bool live, String? playing})> getRadioCart() async => (live: live, playing: null);

  @override
  Future<void> fireJingle(String mediaItemId) async => calls.add('fire:$mediaItemId');

  @override
  Future<void> updateMediaItem(
    String id, {
    String? title,
    String? description,
    String? contentType,
    bool? speechCleanup,
    String? sectionId,
    bool? tvFixed,
  }) async => calls.add('update:$id:speech=$speechCleanup');
}

class _FakeMic extends RadioMicController {
  @override
  RadioMicState build() => const RadioMicState(
    inputs: [RadioInput(name: 'Microphone Array (Realtek(R) Audio)', id: 'mic-1')],
    inputId: 'mic-1',
  );

  @override
  Future<void> loadInputs() async {}
}

Future<void> _loadFonts() async {
  final String flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final File icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final FontLoader loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (!file.existsSync()) continue;
    final FontLoader loader = FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    await loader.load();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late FakeDesk desk;
  late _FakeMediaServer server;

  Future<void> pumpDesk(
    WidgetTester tester, {
    RadioDeskState state = _running,
    Size size = const Size(1400, 420),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    desk = FakeDesk(state);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          radioDeskControllerProvider.overrideWith(() => desk),
          radioMicControllerProvider.overrideWith(_FakeMic.new),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: controlRoomTheme(ThemeData(fontFamily: 'Segoe', useMaterial3: true)),
          home: const Scaffold(body: DeskPanel()),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    RadioDeskState state = _running,
    Size size = const Size(1600, 1000),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    desk = FakeDesk(state);
    server = _FakeMediaServer();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mediaServerRemoteDataSourceProvider.overrideWithValue(server),
          radioMicControllerProvider.overrideWith(_FakeMic.new),
          radioDeskControllerProvider.overrideWith(() => desk),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Segoe', useMaterial3: true),
          home: const Scaffold(body: RadioDesktopScreen(mediaServerConfigured: true)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  }

  testWidgets('the desk shows one strip per state strip and a master', (tester) async {
    await pumpDesk(tester);
    // Strip names show in capitals, as on a console.
    for (final String name in ['MIC 1', 'MIC 2', 'MIXER L/R', 'PLAYER']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('fader-master')), findsOneWidget);
    expect(find.text('Way Maker'), findsOneWidget); // the player's file
    expect(find.text('Headphones (USB Audio)'), findsOneWidget);
  });

  testWidgets('moving a fader calls updateStrip with faderDb', (tester) async {
    await pumpDesk(tester);
    await tester.drag(find.byKey(const ValueKey('fader-s1')), const Offset(0, 60));
    await tester.pump();
    final (String id, Map<String, dynamic> patch) = desk.patches.last;
    expect(id, 's1');
    expect(patch['faderDb'], lessThan(0));
    // Double-tap puts it back to 0 dB.
    await tester.tap(find.byKey(const ValueKey('fader-s1')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const ValueKey('fader-s1')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(desk.patches.last.$2['faderDb'], 0);
  });

  testWidgets('mute toggles', (tester) async {
    await pumpDesk(tester);
    await tester.tap(find.byTooltip('Mute Mic 1'));
    await tester.pump();
    expect(desk.patches.last.$1, 's1');
    expect(desk.patches.last.$2, {'mute': true});
  });

  testWidgets('the settings button opens the detail sheet; preset Music', (tester) async {
    await pumpDesk(tester, size: const Size(1400, 900));
    await tester.tap(find.byTooltip('Settings for Mic 1'));
    await tester.pumpAndSettle();
    expect(find.text('Mic 1 settings'), findsOneWidget);
    expect(find.text('Noise removal'), findsOneWidget);
    expect(find.text('Presence'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Music')));
    await tester.pump();
    expect(desk.patches.last.$1, 's1');
    expect(desk.patches.last.$2, {'preset': 'music'});
  });

  testWidgets('the add-input dialog lists virtual devices last, and splits a 4-channel device', (tester) async {
    await pumpDesk(tester, size: const Size(1400, 900));
    await tester.tap(find.text('Add input'));
    await tester.pumpAndSettle();
    final double umc = tester.getTopLeft(find.text('IN 1-4 (BEHRINGER UMC404HD 192k)')).dy;
    final double realtek = tester.getTopLeft(find.text('Microphone Array (Realtek(R) Audio)')).dy;
    final double steam = tester.getTopLeft(find.text('Microphone (Steam Streaming Microphone)')).dy;
    expect(steam, greaterThan(umc));
    expect(steam, greaterThan(realtek));
    expect(find.text('Virtual: usually silent'), findsOneWidget);

    await tester.tap(find.text('IN 1-4 (BEHRINGER UMC404HD 192k)'));
    await tester.pumpAndSettle();
    expect(find.text('Each channel separately'), findsOneWidget);
    expect(find.text('Main mix (stereo)'), findsOneWidget);
    await tester.tap(find.text('Each channel separately'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Channel 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(desk.calls, contains('addInput:umc:{mono: 3}:studioMic'));
  });

  testWidgets('the player loops a bed', (tester) async {
    await pumpDesk(tester);
    await tester.tap(find.byTooltip('Stop looping'));
    await tester.pump();
    expect(desk.calls, contains('loop:s4:false'));
  });

  testWidgets('a disconnected strip shows Disconnected', (tester) async {
    await pumpDesk(tester);
    expect(find.text('Disconnected'), findsOneWidget);
  });

  testWidgets("the desk explains when it couldn't start, and the microphone still goes live", (tester) async {
    await pumpDesk(
      tester,
      state: const RadioDeskState(problem: "The sound desk couldn't start: the sound engine is not installed"),
    );
    expect(find.textContaining("couldn't start"), findsOneWidget);
    expect(find.text('Microphone Array (Realtek(R) Audio)'), findsOneWidget);
    expect(find.text('Go live'), findsOneWidget);
  });

  testWidgets('the cart pad fires into the desk while it is on air, and to the server otherwise', (tester) async {
    await pumpScreen(
      tester,
      state: _running.copyWith(live: const DeskLive(status: DeskLiveStatus.live)),
    );
    await tester.tap(find.text('Station ID'));
    await tester.pump();
    expect(desk.calls, contains('cart:j1'));
    expect(server.calls, isNot(contains('fire:j1')));
    await unmount(tester);

    await pumpScreen(tester, state: const RadioDeskState());
    server.live = true;
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Station ID'));
    await tester.pump();
    expect(server.calls, contains('fire:j1'));
    expect(desk.calls, isNot(contains('cart:j1')));
    await unmount(tester);
  });

  testWidgets('Play on desk plays a library track on the desk', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.byTooltip('Play "Way Maker" on the desk'));
    await tester.pump();
    expect(desk.calls, contains('playOnDesk:t1'));
    await unmount(tester);
  });

  testWidgets('the speech switch turns on Clean up speech', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.byTooltip('Manage "Sunday sermon: Faith that moves"'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clean up speech'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('update:t2:speech=true'));
    await unmount(tester);
  });

  // Visual check, run with RADIO_SHOT=<dir>: writes PNGs of the studio with the desk.
  testWidgets('screenshots', (tester) async {
    final String? dir = Platform.environment['RADIO_SHOT'];
    if (dir == null) return;
    await tester.runAsync(_loadFonts);
    for (final Size size in const [Size(1600, 1000), Size(1240, 800), Size(1040, 760)]) {
      await pumpScreen(tester, size: size);
      desk.metersOut.add(
        const DeskMeters(
          strips: {
            's1': StripMeter(rmsDb: -22, peakDb: -12, grDb: -3),
            's3': StripMeter(rmsDb: -30, peakDb: -24),
            's4': StripMeter(rmsDb: -26, peakDb: -16, duckDb: -12, positionS: 74),
          },
          masterRmsDb: -18,
          masterPeakDb: -8,
          limiterGrDb: -1.5,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final RenderRepaintBoundary boundary = tester.renderObject(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/desk_${size.width.toInt()}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await unmount(tester);
    }
    await pumpScreen(tester, size: const Size(1400, 900));
    await tester.tap(find.byTooltip('Settings for Mic 1'));
    await tester.pumpAndSettle();
    // The whole view: the dialog sits above the page's own boundary.
    final OffsetLayer layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final ui.Image image = await layer.toImage(Offset.zero & const Size(1400, 900));
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/desk_detail.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    await unmount(tester);
  });
}
