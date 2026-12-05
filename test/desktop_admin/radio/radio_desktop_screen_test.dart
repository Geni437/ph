import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/radio/radio_desktop_screen.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/radio_mic_controller.dart';
import 'package:kingdom_platform/features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A media server with a station on the air, two queued tracks and jingles.
class _FakeMediaServer extends MediaServerRemoteDataSource {
  _FakeMediaServer() : super(Dio());

  final List<String> calls = [];
  bool live = true;
  final List<MediaServerItem> extraItems = [];
  final ValueNotifier<Map<String, MediaUpload>> fakeUploads = ValueNotifier(const {});

  @override
  ValueListenable<Map<String, MediaUpload>> get uploads => fakeUploads;

  @override
  Future<void> restorePausedUploads() async {}

  @override
  Future<({String mediaItemId, String url})> resumeUpload(
    String mediaItemId, {
    void Function(double progress)? onProgress,
  }) async {
    calls.add('resume:$mediaItemId');
    return (mediaItemId: mediaItemId, url: 'x');
  }

  @override
  Future<RadioNow> getRadioNow() async => RadioNow(
    kind: live ? RadioOnAirKind.live : RadioOnAirKind.rotation,
    title: live ? 'Morning Devotion with Pastor Ruth' : 'Way Maker',
    followStudio: false,
    startedAt: DateTime.now().subtract(const Duration(minutes: 12, seconds: 4)),
    nextTitle: 'Goodness of God',
  );

  @override
  Future<List<RadioQueueEntry>> listRadioQueue() async => const [
    RadioQueueEntry(id: 'q1', mediaItemId: 't2', title: 'Sunday sermon: Faith that moves', durationSeconds: 2460),
    RadioQueueEntry(id: 'q2', mediaItemId: 't3', title: 'Worship medley', durationSeconds: 645),
  ];

  @override
  Future<List<RadioScheduleEntry>> listRadioSchedule() async => const [];

  @override
  Future<List<MediaServerItem>> listMediaItems() async => [
    ...extraItems,
    MediaServerItem(id: 't1', title: 'Way Maker', contentType: 'radio_track', status: 'ready', durationSeconds: 302),
    MediaServerItem(
      id: 't2',
      title: 'Sunday sermon: Faith that moves',
      contentType: 'radio_track',
      status: 'ready',
      durationSeconds: 2460,
    ),
    MediaServerItem(
      id: 't3',
      title: 'Worship medley',
      contentType: 'radio_track',
      status: 'ready',
      durationSeconds: 645,
    ),
    MediaServerItem(id: 'j1', title: 'Station ID', contentType: 'jingle', status: 'ready', durationSeconds: 6),
    MediaServerItem(id: 'j2', title: 'Prayer line', contentType: 'jingle', status: 'ready', durationSeconds: 9),
    const MediaServerItem(id: 'j3', title: 'Applause', contentType: 'jingle', status: 'ready', durationSeconds: 4),
  ];

  @override
  Future<({bool live, String? playing})> getRadioCart() async => (live: live, playing: null);

  @override
  Future<void> fireJingle(String mediaItemId) async => calls.add('fire:$mediaItemId');

  @override
  Future<void> queueRadioTrack(String mediaItemId) async => calls.add('queue:$mediaItemId');

  @override
  Future<void> setRadioQueueOrder(List<String> queueIds) async => calls.add('order:${queueIds.join(',')}');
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

/// The sound desk isn't running in these tests (no engine is started).
class _IdleDesk extends RadioDeskController {
  @override
  RadioDeskState build() => const RadioDeskState();
}

/// The desk's engine is up but the desk isn't on the air.
class _RunningDesk extends RadioDeskController {
  final List<String> fired = [];

  @override
  RadioDeskState build() => const RadioDeskState(engineRunning: true);

  @override
  Future<void> fireCart(MediaServerItem jingle) async => fired.add(jingle.id);
}

Future<void> _loadFonts() async {
  // Real glyphs for the screenshot (tests otherwise draw boxes).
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

  Future<_FakeMediaServer> pump(
    WidgetTester tester, {
    Size size = const Size(1600, 1000),
    bool live = true,
    RadioDeskController Function()? desk,
    List<MediaServerItem> extraItems = const [],
    Map<String, MediaUpload> uploads = const {},
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = _FakeMediaServer()..live = live;
    server.extraItems.addAll(extraItems);
    server.fakeUploads.value = uploads;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mediaServerRemoteDataSourceProvider.overrideWithValue(server),
          radioMicControllerProvider.overrideWith(_FakeMic.new),
          radioDeskControllerProvider.overrideWith(desk ?? _IdleDesk.new),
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
    return server;
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  }

  testWidgets('the studio shows on air, the running order and the cartwall', (tester) async {
    final server = await pump(tester);
    expect(find.text('ON AIR'), findsOneWidget);
    expect(find.text('Morning Devotion with Pastor Ruth'), findsWidgets);
    expect(find.text('Goodness of God'), findsOneWidget); // up next
    expect(find.text('Worship medley'), findsWidgets); // queued
    expect(find.text('Station ID'), findsOneWidget); // cart pad

    await tester.tap(find.text('Station ID'));
    await tester.pump();
    expect(server.calls, contains('fire:j1'));

    await tester.tap(find.byTooltip('Play next').first);
    await tester.pump();
    expect(server.calls, contains('queue:t1'));
    await unmount(tester);
  });

  testWidgets('jingle pads are disabled when nothing is live', (tester) async {
    final server = await pump(tester, live: false);
    await tester.tap(find.text('Station ID'));
    await tester.pump();
    expect(server.calls, isNot(contains('fire:j1')));
    expect(find.textContaining('Pads work while you’re live'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets("jingles reach the Studio's live sound while the desk isn't on air", (tester) async {
    final _RunningDesk desk = _RunningDesk();
    final server = await pump(tester, desk: () => desk);
    await tester.tap(find.text('Station ID'));
    await tester.pump();
    expect(server.calls, contains('fire:j1'));
    expect(desk.fired, isEmpty);
    await unmount(tester);
  });

  testWidgets('an unfinished upload says where it stands and can be resumed', (tester) async {
    MediaServerItem processing(String id, String title) =>
        MediaServerItem(id: id, title: title, contentType: 'radio_track', status: 'processing');
    final server = await pump(
      tester,
      extraItems: [
        processing('u1', 'Evening service'),
        processing('u2', 'Choir rehearsal'),
        processing('u3', 'Youth night'),
        processing('u4', 'Old upload'),
      ],
      uploads: const {
        'u1': MediaUpload(mediaItemId: 'u1', title: 'Evening service', phase: MediaUploadPhase.paused, progress: 0.4),
        'u2': MediaUpload(mediaItemId: 'u2', title: 'Choir rehearsal', phase: MediaUploadPhase.waiting),
        'u3': MediaUpload(mediaItemId: 'u3', title: 'Youth night', phase: MediaUploadPhase.sending, progress: 0.25),
      },
    );
    expect(find.text('Upload paused at 40%'), findsOneWidget);
    expect(find.text('Waiting to upload'), findsOneWidget);
    expect(find.text('Uploading 25%'), findsOneWidget);
    expect(find.textContaining("Upload didn't finish"), findsOneWidget);
    expect(find.text('Processing…'), findsNothing);

    await tester.tap(find.byTooltip('Resume uploading "Evening service"'));
    await tester.pump();
    expect(server.calls, contains('resume:u1'));
    await unmount(tester);
  });

  // Visual check, run with RADIO_SHOT=<dir>: writes PNGs of the studio.
  testWidgets('screenshots', (tester) async {
    final String? dir = Platform.environment['RADIO_SHOT'];
    if (dir == null) return;
    await tester.runAsync(_loadFonts);
    for (final Size size in const [Size(1360, 900), Size(1040, 760)]) {
      // With uploads in each state, to see how the library rows show them.
      await pump(
        tester,
        size: size,
        extraItems: const [
          MediaServerItem(id: 'u1', title: 'Evening service', contentType: 'radio_track', status: 'processing'),
          MediaServerItem(id: 'u2', title: 'Choir rehearsal', contentType: 'radio_track', status: 'processing'),
          MediaServerItem(id: 'u3', title: 'Old upload', contentType: 'radio_track', status: 'processing'),
        ],
        uploads: const {
          'u1': MediaUpload(mediaItemId: 'u1', title: 'Evening service', phase: MediaUploadPhase.paused, progress: 0.4),
          'u2': MediaUpload(
            mediaItemId: 'u2',
            title: 'Choir rehearsal',
            phase: MediaUploadPhase.sending,
            progress: 0.25,
          ),
        },
      );
      await tester.pump(const Duration(milliseconds: 300));
      final RenderRepaintBoundary boundary = tester.renderObject(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/radio_${size.width.toInt()}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await unmount(tester);
    }
  });
}
