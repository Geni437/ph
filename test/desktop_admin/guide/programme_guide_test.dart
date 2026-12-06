import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/guide/programme_guide.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tuesday 8 December 2026, 19:20: a weekday with a full evening.
final DateTime _now = DateTime(2026, 12, 8, 19, 20);

class _FakeMediaServer extends MediaServerRemoteDataSource {
  _FakeMediaServer() : super(Dio());

  final List<String> calls = [];

  @override
  ValueListenable<Map<String, MediaUpload>> get uploads => ValueNotifier(const {});

  @override
  Future<void> restorePausedUploads() async {}

  @override
  String get tvSnapshotUrl => 'http://localhost:1/none.jpg';

  @override
  Future<List<TvScheduleEntry>> listTvSchedule() async => [
    TvScheduleEntry.fromJson({'id': 'tv1', 'media_item_id': 'm1', 'title': 'Morning worship', 'start_time': '08:00:00', 'day_of_week': 2, 'duration_seconds': 3600}),
    TvScheduleEntry.fromJson({'id': 'tv2', 'media_item_id': 'm2', 'title': 'Sunday sermon: Faith that moves', 'start_time': '18:30:00', 'day_of_week': 2, 'duration_seconds': 3300}),
    TvScheduleEntry.fromJson({'id': 'tv3', 'media_item_id': 'm3', 'title': 'Youth night replay', 'start_time': '19:15:00', 'day_of_week': 2, 'duration_seconds': 2700}),
    TvScheduleEntry.fromJson({'id': 'tv4', 'media_item_id': 'm4', 'title': 'Christmas carols', 'start_time': '20:30:00', 'air_date': '2026-12-08'}),
  ];

  @override
  Future<List<RadioScheduleEntry>> listRadioSchedule() async => [
    RadioScheduleEntry.fromJson({'id': 'r1', 'title': 'Teaching hour', 'is_live': false, 'media_item_id': 'a1', 'media_title': 'Faith series part 3', 'day_of_week': 2, 'start_time': '18:00:00', 'duration_seconds': 3600}),
    RadioScheduleEntry.fromJson({'id': 'r2', 'title': 'Evening prayer', 'is_live': true, 'day_of_week': 2, 'start_time': '19:00:00', 'duration_minutes': 60}),
  ];

  @override
  Future<List<MediaServerItem>> listMediaItems() async => [
    MediaServerItem.fromJson({'id': 'm1', 'title': 'Morning worship', 'content_type': 'other', 'status': 'ready', 'duration_seconds': 3600}),
    MediaServerItem.fromJson({'id': 'm5', 'title': 'Bible study: Romans 8', 'content_type': 'other', 'status': 'ready', 'duration_seconds': 2520}),
    MediaServerItem.fromJson({'id': 'm6', 'title': 'Church announcements loop', 'content_type': 'tv_filler', 'status': 'ready', 'duration_seconds': 300}),
    MediaServerItem.fromJson({'id': 'm7', 'title': 'Choir rehearsal', 'content_type': 'other', 'status': 'processing'}),
    MediaServerItem.fromJson({'id': 'a1', 'title': 'Faith series part 3', 'content_type': 'radio_track', 'status': 'ready', 'duration_seconds': 3600}),
  ];

  @override
  Future<RadioNow> getRadioNow() async => const RadioNow(kind: RadioOnAirKind.live, title: 'Evening prayer', followStudio: false);

  @override
  Future<TvScheduleEntry> createTvScheduleEntry({required String mediaItemId, required String startTime, int? dayOfWeek, String? airDate}) async {
    calls.add('createTv:$mediaItemId:$startTime:$dayOfWeek:$airDate');
    return TvScheduleEntry(id: 'new', mediaItemId: mediaItemId, title: 'x', startTime: '$startTime:00', dayOfWeek: dayOfWeek, airDate: airDate);
  }

  @override
  Future<void> moveTvScheduleEntry(String id, {String? startTime, int? dayOfWeek, String? airDate}) async =>
      calls.add('moveTv:$id:$startTime:$dayOfWeek');

  @override
  Future<void> deleteTvScheduleEntry(String id) async => calls.add('deleteTv:$id');
}

Future<void> _loadFonts() async {
  // Real glyphs for the screenshot (tests otherwise draw boxes).
  final String flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final File icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (!file.existsSync()) continue;
    await (FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<_FakeMediaServer> pump(WidgetTester tester, {Size size = const Size(1672, 940)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = _FakeMediaServer();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mediaServerRemoteDataSourceProvider.overrideWithValue(server)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Segoe', useMaterial3: true),
          home: Scaffold(body: RepaintBoundary(child: ProgrammeGuide(mediaServerConfigured: true, now: () => _now))),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return server;
  }

  testWidgets('shows both channels with each programme at its time and length', (tester) async {
    await pump(tester);
    expect(find.text('Awaken TV'), findsOneWidget);
    expect(find.text('Awaken Radio'), findsOneWidget);
    expect(find.text('Youth night replay'), findsWidgets);
    expect(find.textContaining('19:15–20:00'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    // The sermon runs to 19:25 but the next programme starts at 19:15.
    expect(find.textContaining('18:30–19:15'), findsOneWidget);
  });

  testWidgets('dragging a file onto the TV row schedules it every Tuesday at the drop time', (tester) async {
    final server = await pump(tester);
    final Finder file = find.text('Bible study: Romans 8');
    final Finder tvRow = find.text('Youth night replay').first;
    final TestGesture gesture = await tester.startGesture(tester.getCenter(file));
    await tester.pump(const Duration(milliseconds: 50));
    // Over the TV row, just after 20:00 (snaps to the end of "Youth night replay").
    final Offset target = tester.getTopLeft(tvRow) + const Offset(260, 10);
    await gesture.moveTo(target);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(target + const Offset(2, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(server.calls.where((c) => c.startsWith('createTv:m5:')), hasLength(1));
    expect(server.calls.single, endsWith(':2:null'));
  });

  testWidgets('a radio file can’t be dropped on the TV row', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.text('Radio'));
    await tester.pump(const Duration(milliseconds: 100));
    final TestGesture gesture = await tester.startGesture(tester.getCenter(find.text('Faith series part 3').last));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(tester.getTopLeft(find.text('Youth night replay').first) + const Offset(260, 10));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(server.calls, isEmpty);
  });

  testWidgets('selecting a programme shows its times and can take it off', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.text('Morning worship').first, warnIfMissed: false);
    await tester.pump();
    // Scrolled to the evening; select the evening programme instead.
    await tester.tap(find.text('Youth night replay').first);
    await tester.pump();
    expect(find.text('19:15 – 20:00'), findsOneWidget);
    await tester.tap(find.text('Take off'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Take off'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('deleteTv:tv3'));
  });

  testWidgets('screenshot', (tester) async {
    await tester.runAsync(_loadFonts);
    await pump(tester);
    await tester.tap(find.text('Youth night replay').first);
    await tester.pump(const Duration(milliseconds: 300));
    final String dir = '${Directory.systemTemp.path}/guide_shots';
    Directory(dir).createSync(recursive: true);
    final RenderRepaintBoundary boundary = tester.renderObject(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final ui.Image image = await boundary.toImage();
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/guide.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('screenshot: $dir/guide.png');
  });
}
