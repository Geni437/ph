import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/routing/admin_routes.dart';
import 'package:kingdom_platform/desktop_admin/modules/events/attendees_csv.dart';
import 'package:kingdom_platform/desktop_admin/modules/events/events_desktop_screen.dart';
import 'package:kingdom_platform/desktop_admin/shell/desktop_nav_items.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/domain/entities/church_event.dart';
import 'package:kingdom_platform/features/events/domain/entities/event_attendee.dart';

import '../../features/events/fakes/fake_events_repository.dart';

final GlobalKey _shotKey = GlobalKey();
final DateTime _now = DateTime.now();

List<ChurchEvent> _all() => [
  ChurchEvent(
    id: 'a1',
    title: 'Youth night',
    startsAt: DateTime(_now.year, _now.month, _now.day + 3, 18),
    endsAt: DateTime(_now.year, _now.month, _now.day + 3, 21),
    location: 'Main hall',
    address: '1 Church St, Windhoek',
    goingCount: 2,
    guestCount: 2,
    notGoingCount: 1,
    cameCount: 1,
  ),
  ChurchEvent(id: 'a2', title: 'Leaders planning', startsAt: _now.add(const Duration(days: 10)), isPublished: false),
  ChurchEvent(id: 'a3', title: 'Carol service', startsAt: _now.subtract(const Duration(days: 30)), goingCount: 40),
];

List<EventAttendee> _attendees() => [
  EventAttendee(
    rsvpId: 'v1',
    userId: 'u1',
    name: 'Jane Doe',
    email: 'jane@example.com',
    phone: '+264 81 555 0101',
    status: RsvpStatus.going,
    guestCount: 2,
    answeredAt: _now.subtract(const Duration(days: 1)),
  ),
  EventAttendee(
    rsvpId: 'v2',
    userId: 'u2',
    name: 'Thomas Nghipondoka',
    status: RsvpStatus.going,
    attended: true,
    answeredAt: _now.subtract(const Duration(days: 2)),
  ),
  EventAttendee(
    rsvpId: 'v3',
    userId: 'u3',
    name: 'Maria Shikongo',
    status: RsvpStatus.notGoing,
    answeredAt: _now.subtract(const Duration(hours: 5)),
  ),
];

Future<FakeEventsRepository> _pump(WidgetTester tester, {Size size = const Size(1600, 1000), ThemeData? theme}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeEventsRepository repo = FakeEventsRepository()
    ..all = _all()
    ..attendeesByEvent = {'a1': _attendees()};
  await tester.pumpWidget(
    ProviderScope(
      overrides: [eventsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: theme ?? DesktopTheme.light,
        debugShowCheckedModeBanner: false,
        builder: (_, child) => RepaintBoundary(key: _shotKey, child: child),
        home: const Scaffold(body: EventsDesktopScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('upcoming, past and drafts filter the list', (tester) async {
    await _pump(tester);
    expect(find.text('Youth night'), findsOneWidget);
    expect(find.text('Carol service'), findsNothing);
    expect(find.text('Leaders planning'), findsNothing);
    await tester.tap(find.textContaining('Past'));
    await tester.pumpAndSettle();
    expect(find.text('Carol service'), findsOneWidget);
    expect(find.text('Youth night'), findsNothing);
    await tester.tap(find.textContaining('Drafts'));
    await tester.pumpAndSettle();
    expect(find.text('Leaders planning'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new event is saved from the form', (tester) async {
    final FakeEventsRepository repo = await _pump(tester);
    await tester.tap(find.text('New event'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Youth night');
    await tester.ensureVisible(find.text('Published', skipOffstage: false));
    await tester.tap(find.text('Published'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save event', skipOffstage: false));
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['save:Youth night:pub=true']);
    expect(find.text('Save event', skipOffstage: false), findsNothing); // dialog closed
  });

  testWidgets('a save that fails keeps the form open with the reason', (tester) async {
    final FakeEventsRepository repo = await _pump(tester);
    repo.saveFailure = const Failure.validation(message: 'Give the event a title.');
    await tester.tap(find.text('New event'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save event', skipOffstage: false));
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();
    expect(find.text('Give the event a title.', skipOffstage: false), findsWidgets);
    expect(find.text('Save event', skipOffstage: false), findsOneWidget);
  });

  testWidgets('an event shows its counts and who answered', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Youth night'));
    await tester.pumpAndSettle();
    expect(find.text("2 going · 1 can't go · 2 guests · 1 came"), findsOneWidget);
    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('Maria Shikongo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ticking came saves it', (tester) async {
    final FakeEventsRepository repo = await _pump(tester);
    await tester.tap(find.text('Youth night'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Came: Jane Doe'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['came:v1:true']);
  });

  testWidgets('publishing and unpublishing', (tester) async {
    final FakeEventsRepository repo = await _pump(tester);
    await tester.tap(find.text('Youth night'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unpublish'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Drafts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leaders planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['publish:a1:false', 'publish:a2:true']);
  });

  testWidgets('deleting asks first', (tester) async {
    final FakeEventsRepository repo = await _pump(tester);
    await tester.tap(find.text('Youth night'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this event?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete:a1']);
  });

  test('the CSV has the agreed columns and escapes quotes', () {
    final String csv = attendeesCsv([
      EventAttendee(
        rsvpId: 'v1',
        userId: 'u1',
        name: 'Jane "JD" Doe',
        email: 'jane@example.com',
        phone: '+264 81',
        status: RsvpStatus.going,
        guestCount: 2,
        attended: true,
        answeredAt: DateTime(2026, 12, 15, 9, 5),
      ),
    ]);
    final List<String> lines = csv.trim().split('\r\n');
    expect(lines.first, '"Name","Email","Phone","Response","Guests","Came","Answered"');
    expect(lines[1], '"Jane ""JD"" Doe","jane@example.com","+264 81","Going","2","Yes","2026-12-15 09:05"');
  });

  test('the CSV opens safely in Excel: UTF-8 marker and no formulas', () {
    final String csv = attendeesCsv([
      EventAttendee(
        rsvpId: 'v1',
        userId: 'u1',
        name: '=HYPERLINK("http://x.test","Zoë")',
        email: '@me',
        phone: '+264 81',
        status: RsvpStatus.going,
        attended: false,
        answeredAt: DateTime(2026, 12, 15, 9, 5),
      ),
    ]);
    expect(csv.startsWith('\uFEFF'), isTrue);
    final List<String> lines = csv.substring(1).trim().split('\r\n');
    expect(lines.first, '"Name","Email","Phone","Response","Guests","Came","Answered"');
    expect(lines[1], startsWith('"\'=HYPERLINK(""http://x.test"",""Zoë"")","\'@me","+264 81",'));
  });

  test('the sidebar lists Events under Community, after Prayer', () {
    final int prayer = desktopNavItems.indexWhere((n) => n.label == 'Prayer');
    final int events = desktopNavItems.indexWhere((n) => n.label == 'Events');
    expect(events, prayer + 1);
    // Prayer starts the Community group; Events sits inside it.
    expect(desktopNavItems[prayer].section, 'Community');
    expect(desktopNavItems[events].section, isNull);
    expect(desktopNavItems[events].route, AdminRoutes.events);
  });

  testWidgets('screenshot', (tester) async {
    final String dir = '${Directory.systemTemp.path}/events_shots';
    Directory(dir).createSync(recursive: true);
    await tester.runAsync(_loadFonts);
    final ThemeData theme = DesktopTheme.light.copyWith(textTheme: DesktopTheme.light.textTheme.apply(fontFamily: 'Segoe'));
    for (final Size size in const [Size(1600, 1000), Size(1280, 720)]) {
      await _pump(tester, size: size, theme: theme);
      await tester.tap(find.text('Youth night'));
      await tester.pumpAndSettle();
      final RenderRepaintBoundary boundary = tester.renderObject(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/admin_events_${size.width.toInt()}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.tap(find.text('New event'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/admin_event_form_${size.width.toInt()}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    }
    // ignore: avoid_print
    print('screenshots: $dir');
  });
}

Future<void> _loadFonts() async {
  final String flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final File icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (file.existsSync()) {
      await (FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
    }
  }
}
