import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/class_broadcaster.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/classroom_services.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/classroom_window.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_class.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/teacher_link.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';

class FakeSocket implements ClassSocket {
  final StreamController<Object?> incoming = StreamController<Object?>();
  final List<Map<String, dynamic>> sent = [];

  @override
  Stream<Object?> get stream => incoming.stream;

  @override
  void send(Object? data) => sent.add(jsonDecode(data! as String) as Map<String, dynamic>);

  @override
  Future<void> close() async {}

  void state(Map<String, Object?> m) => incoming.add(jsonEncode({'type': 'state', 'attendees': 0, 'hands': <Object>[], 'names': <String>[], ...m}));
}

class FakeMedia implements ClassMedia {
  final StreamController<Uint8List> frameCtl = StreamController<Uint8List>.broadcast();
  @override
  Stream<Uint8List> get frames => frameCtl.stream;
  @override
  bool isRunning = false;
  @override
  bool micMuted = false;
  @override
  bool speakerMuted = false;
  final List<String> calls = [];
  final List<Uint8List> speaker = [];
  bool fail = false;
  Completer<void>? gate;

  @override
  void pushSpeaker(Uint8List frame) => speaker.add(frame);

  @override
  Future<void> startPreview(ClassCamera camera) async => calls.add('preview:${camera.path}');

  @override
  Future<void> start({required ClassCamera camera, required RadioInput mic, required String rtmpUrl, String? wsUrl}) async {
    await gate?.future;
    if (fail) throw Exception('camera busy');
    calls.add('start:${camera.path}:${mic.id}:$wsUrl');
    isRunning = true;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    isRunning = false;
  }
}

/// A 1x1 PNG, for a picture the test can decode.
final Uint8List onePixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class FakeServices implements ClassroomServices {
  FakeServices({this.cams = const [ClassCamera(name: 'Integrated Camera', path: r'\\?\cam')]});
  final List<ClassCamera> cams;
  final FakeSocket socket = FakeSocket();
  final FakeMedia media = FakeMedia();
  final List<String> publishKeys = [];
  final List<String> statusWrites = [];

  @override
  Future<void> markStatus(String classId, AdminClassStatus status) async => statusWrites.add(status.name);
  void Function(String reason)? mediaEnded;

  @override
  Future<List<ClassCamera>> cameras() async => cams;

  @override
  Future<List<RadioInput>> microphones() async => const [RadioInput(name: 'Desk mic', id: '{MIC}')];

  @override
  Future<({String rtmpUrl, String? wsUrl})> publishTarget(String streamKey) async {
    publishKeys.add(streamKey);
    return (rtmpUrl: 'rtmp://relay/live/$streamKey', wsUrl: 'wss://api/ingest');
  }

  @override
  ClassMedia createMedia({required void Function(String reason) onEnded}) {
    mediaEnded = onEnded;
    return media;
  }

  @override
  TeacherLink createLink(
    String classId, {
    required void Function(TeacherClassState) onState,
    required void Function(Uint8List) onAudio,
    required void Function() onEnded,
    // ignore: avoid_positional_boolean_parameters, a callback's parameter
    required void Function(bool) onConnection,
  }) =>
      TeacherLink(
        uri: Uri.parse('wss://x/api/pw/class/$classId'),
        connect: (_) => socket,
        onState: onState, onAudio: onAudio, onEnded: onEnded, onConnection: onConnection,
      );
}

final AdminLiveClass klass = AdminLiveClass(
  id: '0123456789abcdef', courseId: 'c1', lessonId: 'l1', title: 'Prayer basics',
  startsAt: DateTime.utc(2026, 12, 30, 17), minutes: 60, status: AdminClassStatus.scheduled,
);

Future<FakeServices> pump(WidgetTester tester, {FakeServices? services}) async {
  await tester.binding.setSurfaceSize(const Size(1280, 820));
  final FakeServices s = services ?? FakeServices();
  await tester.pumpWidget(ProviderScope(
    overrides: [classroomServicesProvider.overrideWithValue(s)],
    child: MaterialApp(theme: DesktopTheme.light, home: ClassroomWindow(liveClass: klass, dayLabel: 'Day 1')),
  ));
  await tester.pumpAndSettle();
  return s;
}

/// A socket event lands one frame after it is added.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

Future<void> pumpRouted(WidgetTester tester, FakeServices s) async {
  await tester.binding.setSurfaceSize(const Size(1280, 820));
  await tester.pumpWidget(ProviderScope(
    overrides: [classroomServicesProvider.overrideWithValue(s)],
    child: MaterialApp(
      theme: DesktopTheme.light,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => openClassroomWindow(context, klass, 'Day 1'),
          child: const Text('open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('opens with the first camera and microphone, ready to go live', (tester) async {
    final FakeServices s = await pump(tester);
    expect(find.text('Prayer basics'), findsOneWidget);
    expect(s.media.calls, [r'preview:\\?\cam'], reason: 'the camera shows in the page straight away');
    expect(find.text('Not live yet'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Go live')).onPressed, isNotNull);
  });

  testWidgets('no camera says what to do and holds Go live', (tester) async {
    await pump(tester, services: FakeServices(cams: const []));
    expect(find.text('No camera found. Plug one in, then refresh.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Go live')).onPressed, isNull);
  });

  testWidgets('going live publishes the class stream and tells the room', (tester) async {
    final FakeServices s = await pump(tester);
    s.socket.state({'live': false});
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Go live'));
    await tester.pumpAndSettle();
    expect(s.publishKeys, ['class-0123456789ab']);
    expect(s.media.calls.last, r'start:\\?\cam:{MIC}:wss://api/ingest');
    expect(s.socket.sent, [{'type': 'start'}]);
    s.socket.state({'live': true, 'attendees': 2, 'names': ['Naomi', 'Boaz']});
    await settle(tester);
    expect(find.text('Live · 2 watching'), findsOneWidget);
    expect(find.text('Boaz'), findsOneWidget);
  });

  testWidgets("a failed start says so and doesn't tell the room", (tester) async {
    final FakeServices s = await pump(tester);
    s.media.fail = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Go live'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't go live"), findsOneWidget);
    expect(s.socket.sent, isEmpty);
  });

  testWidgets('hands can be let in or lowered, and the speaker stopped', (tester) async {
    final FakeServices s = await pump(tester);
    s.socket.state({
      'live': true, 'attendees': 3,
      'hands': [{'userId': 'u1', 'name': 'Naomi'}],
      'speakerId': 'u2', 'speakerName': 'Ruth',
    });
    await settle(tester);
    expect(find.text('Naomi'), findsOneWidget);
    await tester.tap(find.byTooltip('Let Naomi speak'));
    await tester.tap(find.byTooltip("Lower Naomi's hand"));
    expect(find.text('Ruth is speaking'), findsOneWidget);
    await tester.tap(find.text('Stop Ruth'));
    expect(s.socket.sent, [
      {'type': 'accept', 'userId': 'u1'},
      {'type': 'lower', 'userId': 'u1'},
      {'type': 'lower', 'userId': 'u2'},
    ]);
  });

  testWidgets("the speaker's voice goes into the broadcast", (tester) async {
    final FakeServices s = await pump(tester);
    s.socket.incoming.add(Uint8List(640));
    await settle(tester);
    expect(s.media.speaker, hasLength(1));
  });

  testWidgets('ending asks first, then ends for everyone', (tester) async {
    final FakeServices s = await pump(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Go live'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'End class'));
    await tester.pumpAndSettle();
    expect(find.text('End the class for everyone?'), findsOneWidget);
    await tester.tap(find.text('End class').last);
    await tester.pumpAndSettle();
    expect(s.socket.sent.last, {'type': 'end'});
    expect(s.media.calls.last, 'stop');
    expect(find.text('This class has ended'), findsOneWidget);
  });

  testWidgets('a broadcast that stops by itself says why and offers to go live again', (tester) async {
    final FakeServices s = await pump(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Go live'));
    await tester.pumpAndSettle();
    s.media.isRunning = false;
    s.mediaEnded!('The camera stopped');
    await settle(tester);
    expect(find.textContaining('The camera stopped'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Go live again'), findsOneWidget);
  });

  testWidgets('going live and ending write the class as live, then ended', (tester) async {
    final FakeServices s = await pump(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Go live'));
    await tester.pumpAndSettle();
    expect(s.statusWrites, ['live']);
    await tester.tap(find.widgetWithText(FilledButton, 'End class'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End class').last);
    await tester.pumpAndSettle();
    expect(s.statusWrites, ['live', 'ended']);
  });

  testWidgets('a class already live in the list can be ended from the classroom', (tester) async {
    final FakeServices s = FakeServices();
    await tester.binding.setSurfaceSize(const Size(1280, 820));
    await tester.pumpWidget(ProviderScope(
      overrides: [classroomServicesProvider.overrideWithValue(s)],
      child: MaterialApp(
        theme: DesktopTheme.light,
        home: ClassroomWindow(
          liveClass: AdminLiveClass(
            id: klass.id, courseId: 'c1', lessonId: 'l1', title: klass.title,
            startsAt: klass.startsAt, minutes: 60, status: AdminClassStatus.live,
          ),
          dayLabel: 'Day 1',
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'End class'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End class').last);
    await tester.pumpAndSettle();
    expect(s.statusWrites, ['ended']);
  });

  testWidgets('leaving while the camera starts leaves nothing running', (tester) async {
    final FakeServices s = FakeServices();
    s.media.gate = Completer<void>();
    await pumpRouted(tester, s);
    await tester.tap(find.widgetWithText(FilledButton, 'Go live'));
    await tester.pump();
    // The Go live spinner never settles; step time instead.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('End class').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('open'), findsOneWidget);
    s.media.gate!.complete();
    await tester.pumpAndSettle();
    expect(s.media.isRunning, isFalse);
    expect(s.socket.sent.where((m) => m['type'] == 'start'), isEmpty);
  });

  testWidgets('the camera shows inside the classroom, not in a window of its own', (tester) async {
    final FakeServices s = await pump(tester);
    expect(find.byKey(const ValueKey('class-preview')), findsNothing);
    s.media.frameCtl.add(onePixel);
    await settle(tester);
    expect(find.byKey(const ValueKey('class-preview')), findsOneWidget);
  });

  testWidgets('my mic mutes and unmutes from the control bar', (tester) async {
    final FakeServices s = await pump(tester);
    await tester.tap(find.byTooltip('Mute your mic'));
    await tester.pump();
    expect(s.media.micMuted, isTrue);
    expect(find.text('Your mic is off'), findsOneWidget);
    await tester.tap(find.byTooltip('Unmute your mic'));
    await tester.pump();
    expect(s.media.micMuted, isFalse);
  });

  testWidgets('the speaking member can be muted and unmuted', (tester) async {
    final FakeServices s = await pump(tester);
    s.socket.state({'live': true, 'attendees': 1, 'speakerId': 'u2', 'speakerName': 'Ruth', 'names': ['Ruth']});
    await settle(tester);
    await tester.tap(find.byTooltip('Mute Ruth'));
    await tester.pump();
    expect(s.media.speakerMuted, isTrue);
    await tester.tap(find.byTooltip('Unmute Ruth'));
    await tester.pump();
    expect(s.media.speakerMuted, isFalse);
  });

  testWidgets('raised hands sit at the top of the people panel', (tester) async {
    final FakeServices s = await pump(tester);
    s.socket.state({
      'live': true, 'attendees': 2,
      'hands': [{'userId': 'u1', 'name': 'Naomi'}],
      'names': ['Boaz', 'Naomi'],
    });
    await settle(tester);
    expect(find.text('Raised hands (1)'), findsOneWidget);
    expect(find.text('In the class (2)'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Raised hands (1)')).dy, lessThan(tester.getTopLeft(find.text('In the class (2)')).dy));
  });

  testWidgets('a different camera is previewed straight away', (tester) async {
    final FakeServices s = await pump(tester, services: FakeServices(cams: const [
      ClassCamera(name: 'Integrated Camera', path: 'a'),
      ClassCamera(name: 'USB camera', path: 'b'),
    ]));
    await tester.tap(find.byTooltip('Camera and microphone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Integrated Camera').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('USB camera').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(s.media.calls.last, 'preview:b');
  });
}
