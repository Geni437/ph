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
    TvScheduleEntry.fromJson({'id': 'tv2', 'media_item_id': 'm2', 'title': 'Sunday sermon: Faith that moves', 'start_time': '18:30:00', 'day_of_week': 2, 'duration_seconds': 2820}),
    TvScheduleEntry.fromJson({'id': 'tv3', 'media_item_id': 'm3', 'title': '11 Years of Stomach Pain: Testimony', 'start_time': '19:17:00', 'day_of_week': 2, 'duration_seconds': 223}),
    TvScheduleEntry.fromJson({'id': 'tv4', 'media_item_id': 'm4', 'title': 'All Night Highlight Session', 'start_time': '19:20:43', 'day_of_week': 2, 'duration_seconds': 200}),
    TvScheduleEntry.fromJson({'id': 'tv5', 'media_item_id': 'm5', 'title': 'Youth night replay', 'start_time': '19:24:03', 'day_of_week': 2, 'duration_seconds': 2700}),
    TvScheduleEntry.fromJson({'id': 'tv6', 'media_item_id': 'm6', 'title': 'Christmas carols', 'start_time': '20:30:00', 'air_date': '2026-12-08'}),
  ];

  @override
  Future<List<RadioScheduleEntry>> listRadioSchedule() async => [
    RadioScheduleEntry.fromJson({'id': 'r1', 'title': 'Teaching hour', 'is_live': false, 'media_item_id': 'a1', 'media_title': 'Faith series part 3', 'day_of_week': 2, 'start_time': '18:00:00', 'duration_seconds': 3600}),
    RadioScheduleEntry.fromJson({'id': 'r2', 'title': 'Evening prayer', 'is_live': true, 'day_of_week': 2, 'start_time': '19:00:00', 'duration_minutes': 60}),
  ];

  @override
  Future<List<MediaServerItem>> listMediaItems() async => [
    MediaServerItem.fromJson({'id': 'm1', 'title': 'Morning worship', 'content_type': 'other', 'status': 'ready', 'duration_seconds': 3600}),
    MediaServerItem.fromJson({'id': 'm5', 'title': 'Bible study: Romans 8', 'content_type': 'other', 'status': 'ready', 'duration_seconds': 2520, 'tv_fixed': true}),
    MediaServerItem.fromJson({'id': 'm8', 'title': 'THE WEEK OF GOOD NEWS – a very long video title copied straight from the original upload', 'content_type': 'other', 'status': 'ready', 'duration_seconds': 223}),
    MediaServerItem.fromJson({'id': 'p1', 'title': 'Faith that heals', 'content_type': 'tv_filler', 'status': 'ready', 'duration_seconds': 1800, 'section_id': 's1', 'sort_order': 1}),
    MediaServerItem.fromJson({'id': 'p2', 'title': 'Walking in love', 'content_type': 'tv_filler', 'status': 'ready', 'duration_seconds': 1200, 'section_id': 's1', 'sort_order': 2}),
    MediaServerItem.fromJson({'id': 'p3', 'title': 'Healed after 11 years', 'content_type': 'tv_filler', 'status': 'ready', 'duration_seconds': 600, 'section_id': 's2', 'sort_order': 1}),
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

  @override
  Future<List<TvSection>> fetchTvSections() async => const [
    TvSection(id: 's1', name: 'Sermons', sortOrder: 1, itemCount: 2),
    TvSection(id: 's2', name: 'Testimonies', sortOrder: 2, itemCount: 1),
    TvSection(id: 's3', name: 'Worship', sortOrder: 3),
  ];

  /// The playlist fills 09:00–18:30 and 21:00–23:00 with three videos, back to back.
  int planFetches = 0;

  @override
  Future<List<PlaylistBlock>> fetchTvPlan(DateTime day) async {
    planFetches++;
    const List<(String, String, String, int)> cycle = [
      ('p1', 'Faith that heals', 'Sermons', 1800),
      ('p2', 'Walking in love', 'Sermons', 1200),
      ('p3', 'Healed after 11 years', 'Testimonies', 600),
    ];
    final List<PlaylistBlock> out = [];
    for (final (int from, int toHour, int toMinute) in const [(9, 18, 30), (21, 23, 0)]) {
      DateTime t = DateTime(day.year, day.month, day.day, from);
      final DateTime end = DateTime(day.year, day.month, day.day, toHour, toMinute);
      for (int i = 0; t.isBefore(end); i++) {
        final (String id, String title, String section, int seconds) = cycle[i % 3];
        final DateTime next = t.add(Duration(seconds: seconds));
        out.add(PlaylistBlock(mediaItemId: id, title: title, sectionName: section, startsAt: t, endsAt: next.isAfter(end) ? end : next));
        t = next;
      }
    }
    return out;
  }

  @override
  Future<void> setMediaOrder(List<String> ids) async => calls.add('order:${ids.join(',')}');

  @override
  Future<void> updateMediaItem(
    String id, {
    String? title,
    String? description,
    String? contentType,
    bool? speechCleanup,
    String? sectionId,
    bool? tvFixed,
  }) async => calls.add('update:$id:fixed=$tvFixed:section=$sectionId');

  @override
  Future<void> deleteTvSection(String id) async {
    calls.add('deleteSection:$id');
    throw DioException(
      requestOptions: RequestOptions(),
      response: Response(
        requestOptions: RequestOptions(),
        statusCode: 409,
        data: {'error': 'Move or delete the videos in this section first'},
      ),
      type: DioExceptionType.badResponse,
    );
  }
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

  testWidgets('shows both channels with each programme at its exact time and length', (tester) async {
    await pump(tester);
    expect(find.text('Awaken TV'), findsWidgets);
    expect(find.text('Awaken Radio'), findsWidgets);
    // The running order lists the evening to the second.
    expect(find.text('19:17 – 19:20:43'), findsOneWidget);
    expect(find.text('3:43'), findsWidgets);
    // The sermon runs to 19:17 but is followed straight on; no overlap left.
    expect(find.text('18:30 – 19:17'), findsOneWidget);
  });

  Future<void> dragFile(WidgetTester tester, String file, Offset target) async {
    final TestGesture gesture = await tester.startGesture(tester.getCenter(find.text(file).last));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(target);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(target + const Offset(1, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('a file dropped on top of programmes lands straight after them, every Tuesday', (tester) async {
    final server = await pump(tester);
    // Drop onto the middle of the short songs: it must not overlap. The
    // 42-minute file doesn't fit before the 20:30 carols (half an hour, length
    // not measured yet), so it goes straight after them.
    final Offset row = tester.getCenter(find.byTooltip(RegExp('All Night Highlight Session')).first);
    await dragFile(tester, 'Bible study: Romans 8', row);
    expect(server.calls.single, startsWith('createTv:m5:'));
    final String start = server.calls.single.split(':').sublist(2, 5).join(':');
    expect(start, '21:00:00');
    expect(server.calls.single, endsWith(':2:null'));
  });

  testWidgets('a radio file can’t be dropped on the TV row', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.text('Radio'));
    await tester.pump(const Duration(milliseconds: 100));
    await dragFile(tester, 'Faith series part 3', tester.getCenter(find.byTooltip(RegExp('Youth night replay')).first));
    expect(server.calls, isEmpty);
  });

  testWidgets('selecting a programme shows its times and can take it off', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.text('19:24:03 – 20:09:03'));
    await tester.pump();
    expect(find.text('Youth night replay'), findsWidgets);
    expect(find.text('PREVIEW'), findsOneWidget);
    await tester.tap(find.text('Take off'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Take off').last);
    await tester.pumpAndSettle();
    expect(server.calls, contains('deleteTv:tv5'));
  });

  testWidgets('the playlist fills the free time, in the running order with its section', (tester) async {
    await pump(tester);
    expect(find.text('Playlist · Sermons'), findsWidgets);
    expect(find.text('Playlist · Testimonies'), findsWidgets);
    expect(find.text('21:00 – 21:30'), findsOneWidget);
  });

  testWidgets('the library groups videos under their sections, then the ones not sorted yet', (tester) async {
    await pump(tester);
    expect(find.text('SERMONS'), findsOneWidget);
    expect(find.text('TESTIMONIES'), findsOneWidget);
    expect(find.text('WORSHIP'), findsOneWidget);
    expect(find.text('NOT SORTED YET'), findsOneWidget);
    expect(find.text('FIXED-TIME PROGRAMMES'), findsNothing);
    final double sermons = tester.getTopLeft(find.text('SERMONS')).dy;
    final double testimonies = tester.getTopLeft(find.text('TESTIMONIES')).dy;
    final double unsorted = tester.getTopLeft(find.text('NOT SORTED YET')).dy;
    expect(tester.getTopLeft(find.text('Walking in love').last).dy, inExclusiveRange(sermons, testimonies));
    expect(tester.getTopLeft(find.text('Morning worship').last).dy, greaterThan(unsorted));
    expect(tester.getTopLeft(find.text('Bible study: Romans 8').last).dy, greaterThan(unsorted));
  });

  testWidgets('every video plays in its turn unless it is set to a fixed time', (tester) async {
    await pump(tester);
    // Morning worship, the week of good news and the three section videos.
    expect(find.text('Plays in its turn'), findsNWidgets(5));
    expect(find.text('Fixed time · drag onto the timeline'), findsOneWidget);
  });

  testWidgets('a video in the loop isn’t dragged onto the timeline', (tester) async {
    final server = await pump(tester);
    final Offset row = tester.getCenter(find.byTooltip(RegExp('All Night Highlight Session')).first);
    await dragFile(tester, 'Faith that heals', row);
    expect(server.calls.where((c) => c.startsWith('createTv')), isEmpty);
  });

  testWidgets('a video is set to a fixed time, and back, from its menu', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.byTooltip('Manage "Faith that heals"'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed time (leave the loop)'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('update:p1:fixed=true:section=null'));
    await tester.tap(find.byTooltip('Manage "Bible study: Romans 8"'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play in the loop'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('update:m5:fixed=false:section=null'));
  });

  testWidgets('a video not sorted yet can be moved into a section', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.byTooltip('Manage "Morning worship"'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to Worship'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('update:m1:fixed=null:section=s3'));
  });

  testWidgets('a programme dropped over the playlist lands where it was dropped', (tester) async {
    final server = await pump(tester);
    // Morning worship runs 08:00–09:00; the playlist fills 09:00–18:30. Drop at 09:30.
    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.pump(const Duration(milliseconds: 100));
    }
    final Finder worship = find.byTooltip(RegExp('^Morning worship')).first;
    // To the timeline's left edge, so 09:30 is on screen too.
    await Scrollable.ensureVisible(tester.element(worship));
    await tester.pump(const Duration(milliseconds: 200));
    final Rect block = tester.getRect(worship);
    final double pxPerSecond = block.width / 3600;
    final Offset at0930 = Offset(block.right + 1800 * pxPerSecond + 14, block.center.dy);
    await dragFile(tester, 'Bible study: Romans 8', at0930);
    expect(server.calls.single, startsWith('createTv:m5:'));
    expect(server.calls.single.split(':').sublist(2, 4).join(':'), '09:30');
  });

  testWidgets('scheduling a programme refreshes the playlist around it', (tester) async {
    final server = await pump(tester);
    final int before = server.planFetches;
    await tester.tap(find.text('19:24:03 – 20:09:03'));
    await tester.pump();
    await tester.tap(find.text('Take off'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Take off').last);
    await tester.pumpAndSettle();
    expect(server.calls, contains('deleteTv:tv5'));
    expect(server.planFetches, greaterThan(before));
  });

  testWidgets('a section with videos can’t be deleted, and says why', (tester) async {
    final server = await pump(tester);
    await tester.tap(find.byTooltip('Manage the Sermons section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete section'));
    await tester.pumpAndSettle();
    expect(server.calls, contains('deleteSection:s1'));
    expect(find.text('Move or delete the videos in this section first'), findsOneWidget);
  });

  testWidgets('screenshot', (tester) async {
    await tester.runAsync(_loadFonts);
    final String dir = '${Directory.systemTemp.path}/guide_shots';
    Directory(dir).createSync(recursive: true);
    for (final Size size in const [Size(1600, 900), Size(1280, 720)]) {
      await pump(tester, size: size);
      // A programme, then a playlist video, each selected and scrolled to.
      for (final (String row, String suffix) in const [('19:24:03 – 20:09:03', ''), ('21:30 – 21:50', '_playlist')]) {
        await tester.tap(find.text(row));
        await tester.pump(const Duration(milliseconds: 300));
        final RenderRepaintBoundary boundary = tester.renderObject(find.byType(RepaintBoundary).first);
        await tester.runAsync(() async {
          final ui.Image image = await boundary.toImage();
          final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$dir/guide_${size.width.toInt()}$suffix.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    }
    // ignore: avoid_print
    print('screenshots: $dir');
  });
}
