import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/routing/app_routes.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/domain/entities/church_event.dart';
import 'package:kingdom_platform/features/events/presentation/event_dates.dart';
import 'package:kingdom_platform/features/events/presentation/providers/open_link_provider.dart';
import 'package:kingdom_platform/features/events/presentation/screens/event_detail_screen.dart';
import 'package:kingdom_platform/features/events/presentation/screens/events_screen.dart';
import 'package:kingdom_platform/features/events/presentation/widgets/event_card.dart';
import 'package:kingdom_platform/features/events/presentation/widgets/rsvp_bar.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/live_service_providers.dart';

import '../fakes/fake_events_repository.dart';

final DateTime _now = DateTime.now();
final GlobalKey _shotKey = GlobalKey();

List<ChurchEvent> _events() => [
  ChurchEvent(
    id: 'e1',
    title: 'Youth night',
    startsAt: DateTime(_now.year, _now.month, _now.day + 2, 18),
    endsAt: DateTime(_now.year, _now.month, _now.day + 2, 21),
    location: 'Main hall',
    address: '1 Church St, Windhoek',
    description: 'Worship, games and food. Bring a friend.',
    goingCount: 4,
    guestCount: 3,
  ),
  ChurchEvent(
    id: 'e2',
    title: 'Prayer breakfast',
    startsAt: DateTime(_now.year, _now.month, _now.day + 40, 8),
    location: 'Fellowship room',
  ),
];

final List<String> _opened = [];

Future<FakeEventsRepository> _pump(
  WidgetTester tester, {
  String initial = '/events',
  String? userId = 'u1',
  Size size = const Size(412, 915),
  FakeEventsRepository? repo,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeEventsRepository fake = repo ?? (FakeEventsRepository()..events = _events());
  final GoRouter router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/events',
        builder: (_, state) => EventsScreen(onlyMine: state.uri.queryParameters['mine'] == '1'),
      ),
      GoRoute(path: '/events/:id', builder: (_, state) => EventDetailScreen(eventId: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const Scaffold(body: Text('LOGIN SCREEN'))),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(fake),
        signedInUserIdProvider.overrideWithValue(userId),
        openLinkProvider.overrideWithValue((uri) async {
          _opened.add(uri.toString());
          return true;
        }),
      ],
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        builder: (_, child) => RepaintBoundary(key: _shotKey, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(_opened.clear);

  testWidgets('events are grouped by month', (tester) async {
    await _pump(tester);
    final List<ChurchEvent> events = _events();
    expect(find.text(monthYear(events[0].startsAt)), findsOneWidget);
    expect(find.text(monthYear(events[1].startsAt)), findsOneWidget);
    expect(find.text('Youth night'), findsOneWidget);
    expect(find.text('Prayer breakfast'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no events says what is coming', (tester) async {
    await _pump(tester, repo: FakeEventsRepository());
    expect(find.text('No events are planned right now. Check back soon.'), findsOneWidget);
  });

  testWidgets('an event opens its details', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Youth night'));
    await tester.pumpAndSettle();
    expect(find.text('Worship, games and food. Bring a friend.'), findsOneWidget);
    // 4 members going with 3 guests between them: 7 people are coming.
    expect(find.text('7 going'), findsOneWidget);
    expect(find.text('Get directions'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing Going saves it and shows guests', (tester) async {
    final FakeEventsRepository repo = await _pump(tester, initial: '/events/e1');
    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['rsvp:e1:going:0']);
    expect(find.text('Bringing guests'), findsOneWidget);
    expect(find.text('See you there'), findsOneWidget);
    await tester.tap(find.byTooltip('Add a guest'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'rsvp:e1:going:1');
    expect(find.text('1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the toast leave
  });

  testWidgets("Can't go saves with no guests", (tester) async {
    final FakeEventsRepository repo = FakeEventsRepository()
      ..events = _events()
      ..answers = {'e1': const MyRsvp(eventId: 'e1', status: RsvpStatus.going, guestCount: 2)};
    await _pump(tester, initial: '/events/e1', repo: repo);
    expect(find.text('Bringing guests'), findsOneWidget);
    await tester.tap(find.text("Can't go"));
    await tester.pumpAndSettle();
    expect(repo.calls, ['rsvp:e1:not_going:0']);
    expect(find.text('Bringing guests'), findsNothing);
    expect(find.text('Thanks for letting us know'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the toast leave
  });

  testWidgets('guests stop at 10', (tester) async {
    final FakeEventsRepository repo = FakeEventsRepository()
      ..events = _events()
      ..answers = {'e1': const MyRsvp(eventId: 'e1', status: RsvpStatus.going, guestCount: 10)};
    await _pump(tester, initial: '/events/e1', repo: repo);
    await tester.tap(find.byTooltip('Add a guest'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
  });

  testWidgets('signed out, Going goes to sign-in', (tester) async {
    final FakeEventsRepository repo = await _pump(tester, initial: '/events/e1', userId: null);
    expect(find.text("Sign in to let us know you're coming"), findsOneWidget);
    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN SCREEN'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('a past event cannot be answered', (tester) async {
    final FakeEventsRepository repo = FakeEventsRepository()
      ..events = [ChurchEvent(id: 'old', title: 'Last week', startsAt: _now.subtract(const Duration(days: 7)))];
    await _pump(tester, initial: '/events/old', repo: repo);
    expect(find.text('This event has ended.'), findsOneWidget);
    expect(find.text('Going'), findsNothing);
  });

  testWidgets('directions open the map search for the address', (tester) async {
    await _pump(tester, initial: '/events/e1');
    await tester.tap(find.text('Get directions'));
    await tester.pumpAndSettle();
    expect(_opened.single, contains('1+Church+St'));
  });

  testWidgets('a bare event still looks finished', (tester) async {
    final String longTitle = List.filled(12, 'Celebration').join(' ');
    final FakeEventsRepository repo = FakeEventsRepository()
      ..events = [
        ChurchEvent(id: 'bare', title: longTitle, startsAt: _now.add(const Duration(days: 3)), description: 'Long ' * 300),
      ];
    await _pump(tester, repo: repo, size: const Size(360, 780));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(longTitle));
    await tester.pumpAndSettle();
    expect(find.text('Get directions'), findsNothing);
    await tester.scrollUntilVisible(find.text("No one yet. Be the first!"), 200);
    expect(find.text("No one yet. Be the first!"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("My events shows only what I'm going to", (tester) async {
    final FakeEventsRepository repo = FakeEventsRepository()
      ..events = _events()
      ..answers = {'e2': const MyRsvp(eventId: 'e2', status: RsvpStatus.going)};
    await _pump(tester, initial: '/events?mine=1', repo: repo);
    expect(find.text('My events'), findsOneWidget);
    expect(find.text('Prayer breakfast'), findsOneWidget);
    expect(find.text('Youth night'), findsNothing);
  });

  testWidgets('My events empty points to all events', (tester) async {
    await _pump(tester, initial: '/events?mine=1');
    expect(find.text("You haven't said you're going to anything yet."), findsOneWidget);
    await tester.tap(find.text('See all events'));
    await tester.pumpAndSettle();
    expect(find.text('Youth night'), findsOneWidget);
  });

  testWidgets('the answer bar is slim and the key details stay in view', (tester) async {
    await _pump(tester, initial: '/events/e1', size: const Size(360, 780));
    final Rect bar = tester.getRect(find.byType(RsvpBar));
    expect(bar.height, lessThanOrEqualTo(76));
    for (final String label in ['Going', "Can't go"]) {
      expect(tester.getRect(find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first).height, lessThanOrEqualTo(44));
    }
    for (final Finder f in [find.text('Youth night'), find.text('Get directions'), find.text('7 going')]) {
      expect(tester.getRect(f).bottom, lessThanOrEqualTo(bar.top), reason: '$f is hidden');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('going with guests stays compact', (tester) async {
    final FakeEventsRepository repo = FakeEventsRepository()
      ..events = _events()
      ..answers = {'e1': const MyRsvp(eventId: 'e1', status: RsvpStatus.going, guestCount: 2)};
    await _pump(tester, initial: '/events/e1', size: const Size(360, 780), repo: repo);
    expect(tester.getRect(find.byType(RsvpBar)).height, lessThanOrEqualTo(120));
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a tablet the details keep a readable width', (tester) async {
    await _pump(tester, initial: '/events/e1', size: const Size(1000, 1200));
    expect(tester.getRect(find.byType(EventCover)).width, lessThanOrEqualTo(640));
    expect(tester.takeException(), isNull);
  });

  testWidgets('directions and the going count sit side by side', (tester) async {
    await _pump(tester, initial: '/events/e1');
    final Rect directions = tester.getRect(find.text('Get directions'));
    final Rect going = tester.getRect(find.text('7 going'));
    expect((directions.center.dy - going.center.dy).abs(), lessThan(8));
  });

  testWidgets('screenshot', (tester) async {
    final String dir = '${Directory.systemTemp.path}/events_shots';
    Directory(dir).createSync(recursive: true);
    await tester.runAsync(_loadFonts);
    final ThemeData theme = AppTheme.light.copyWith(textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Segoe'));
    Future<void> shot(String name) async {
      final RenderRepaintBoundary boundary = tester.renderObject(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    for (final Size size in const [Size(360, 780), Size(412, 915)]) {
      final String w = '${size.width.toInt()}';
      final FakeEventsRepository repo = FakeEventsRepository()
        ..events = _events()
        ..answers = {'e1': const MyRsvp(eventId: 'e1', status: RsvpStatus.going, guestCount: 2)};
      await _pump(tester, size: size, theme: theme, repo: repo);
      await shot('events_list_$w');
      await tester.tap(find.text('Youth night'));
      await tester.pumpAndSettle();
      await shot('events_detail_going_$w');
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, size: size, theme: theme, initial: '/events/e2');
      await shot('events_detail_unanswered_$w');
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
  final Directory pub = Directory('${Platform.environment['LOCALAPPDATA']}/Pub/Cache/hosted/pub.dev');
  final File? lucide = pub.existsSync()
      ? pub
            .listSync()
            .whereType<Directory>()
            .where((d) => d.path.contains('lucide_icons_flutter'))
            .map((d) => File('${d.path}/assets/lucide.ttf'))
            .where((f) => f.existsSync())
            .firstOrNull
      : null;
  if (lucide != null) {
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(Future.value(ByteData.sublistView(lucide.readAsBytesSync())))).load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (file.existsSync()) {
      await (FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
    }
  }
}
