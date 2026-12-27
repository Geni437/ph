import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/routing/admin_routes.dart';
import 'package:kingdom_platform/desktop_admin/modules/prayer_watch/prayer_watch_repository.dart';
import 'package:kingdom_platform/desktop_admin/modules/prayer_watch/prayer_watch_screen.dart';
import 'package:kingdom_platform/desktop_admin/shell/desktop_nav_items.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';

/// In-memory stand-in for Supabase + the server status route.
class FakePrayerWatchRepository implements PrayerWatchRepository {
  final List<PwWatchRow> watches = [];
  final Map<String, List<PwSlotRow>> slots = {};
  final Map<String, PwSlotState> states = {};
  final List<String> calls = [];
  final List<PwWatchDraft> drafts = [];
  int assignedLossOnNextGenerate = 0;
  int _ids = 0;

  @override
  Future<List<PwWatchRow>> listWatches() async => List.of(watches);

  @override
  Future<PwWatchRow> saveWatch(PwWatchDraft d) async {
    calls.add('save:${d.title}');
    drafts.add(d);
    final PwWatchRow row = PwWatchRow(
      id: d.id ?? 'w${++_ids}',
      title: d.title,
      focus: d.focus,
      startsAt: d.startsAt,
      endsAt: d.endsAt,
      slotMinutes: d.slotMinutes,
      published: watches.where((w) => w.id == d.id).firstOrNull?.published ?? false,
    );
    watches
      ..removeWhere((w) => w.id == row.id)
      ..add(row);
    return row;
  }

  @override
  Future<int> generateSlots(String watchId, {bool confirm = false}) async {
    if (assignedLossOnNextGenerate > 0 && !confirm) {
      throw AssignedSlotsException(assignedLossOnNextGenerate);
    }
    assignedLossOnNextGenerate = 0;
    calls.add('generate:$watchId:confirm=$confirm');
    final PwWatchRow w = watches.firstWhere((w) => w.id == watchId);
    final List<PwSlotRow> out = [];
    for (DateTime t = w.startsAt; t.isBefore(w.endsAt); t = t.add(Duration(minutes: w.slotMinutes))) {
      final PwSlotRow? old = slots[watchId]?.where((s) => s.startsAt == t).firstOrNull;
      out.add(old ?? PwSlotRow(id: '$watchId-${t.millisecondsSinceEpoch}', startsAt: t, endsAt: t.add(Duration(minutes: w.slotMinutes))));
    }
    slots[watchId] = out;
    return out.length;
  }

  @override
  Future<List<PwSlotRow>> slotsOf(String watchId) async => List.of(slots[watchId] ?? const []);

  @override
  Future<void> assign(String slotId, PwMember? member) async {
    calls.add('assign:$slotId:${member?.name}');
    for (final List<PwSlotRow> list in slots.values) {
      final int i = list.indexWhere((s) => s.id == slotId);
      if (i >= 0) list[i] = list[i].copyWith(member: member, clearMember: member == null);
    }
  }

  @override
  Future<List<PwMember>> searchMembers(String query) async => [
    const PwMember(id: 'm1', name: 'Ndapewa Shikongo'),
    const PwMember(id: 'm2', name: 'Johannes Nghipandulwa'),
  ].where((m) => m.name.toLowerCase().contains(query.toLowerCase())).toList();

  @override
  Future<void> savePoints(String slotId, List<String> points) async => calls.add('points:$slotId:${points.length}');

  @override
  Future<void> publish(String watchId) async {
    calls.add('publish:$watchId');
    final int i = watches.indexWhere((w) => w.id == watchId);
    watches[i] = watches[i].copyWith(published: true);
  }

  @override
  Future<Map<String, PwSlotState>> status(String watchId) async => Map.of(states);
}

Future<FakePrayerWatchRepository> _pump(WidgetTester tester, {FakePrayerWatchRepository? repo}) async {
  tester.view
    ..physicalSize = const Size(1600, 1100)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakePrayerWatchRepository r = repo ?? FakePrayerWatchRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prayerWatchRepositoryProvider.overrideWithValue(r)],
      child: MaterialApp(
        theme: DesktopTheme.light,
        home: const Scaffold(body: PrayerWatchScreen(pollStatus: false)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return r;
}

Future<FakePrayerWatchRepository> _withWatch(WidgetTester tester) async {
  final FakePrayerWatchRepository repo = FakePrayerWatchRepository();
  await repo.saveWatch(
    PwWatchDraft(
      title: 'Weekend Watch',
      focus: 'our city',
      startsAt: DateTime(2031, 1, 3, 18),
      endsAt: DateTime(2031, 1, 5, 6),
      slotMinutes: 60,
    ),
  );
  await repo.generateSlots('w1');
  repo.calls.clear();
  await _pump(tester, repo: repo);
  await tester.tap(find.text('Weekend Watch'));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('Prayer Watch ends the Community group, after Testimonies', () {
    final int testimonies = desktopNavItems.indexWhere((i) => i.route == AdminRoutes.testimonies);
    expect(desktopNavItems[testimonies + 1].label, 'Prayer Watch');
    expect(desktopNavItems[testimonies + 1].route, AdminRoutes.prayerWatch);
    expect(desktopNavItems[testimonies + 1].section, isNull);
    expect(desktopNavItems[testimonies + 2].section, 'People & giving');
  });

  test('watch names follow the night hours', () {
    expect(nightWatchTitle(DateTime(2031, 1, 3, 17, 59)), 'Day');
    expect(nightWatchTitle(DateTime(2031, 1, 3, 18)), 'First watch');
    expect(nightWatchTitle(DateTime(2031, 1, 3, 23, 30)), 'Second watch');
    expect(nightWatchTitle(DateTime(2031, 1, 4)), 'Third watch');
    expect(nightWatchTitle(DateTime(2031, 1, 4, 5, 59)), 'Fourth watch');
    expect(nightWatchTitle(DateTime(2031, 1, 4, 6)), 'Day');
  });

  testWidgets('a new watch is created with its hourly slots', (tester) async {
    final FakePrayerWatchRepository repo = await _pump(tester);
    await tester.tap(find.text('New watch'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pw-title')), 'Weekend Watch');
    await tester.tap(find.text('Save watch'));
    await tester.pumpAndSettle();
    expect(repo.calls.first, 'save:Weekend Watch');
    expect(repo.calls[1], startsWith('generate:'));
    // The default span is Friday 18:00 to Sunday 06:00: 36 hourly slots.
    expect(repo.slots.values.first.length, 36);
    expect(find.text('Not assigned', skipOffstage: false), findsNWidgets(36));
    expect(find.text('First watch', skipOffstage: false), findsWidgets);
    expect(find.text('Fourth watch', skipOffstage: false), findsWidgets);
  });

  testWidgets('assigning a member from the picker shows their name', (tester) async {
    final FakePrayerWatchRepository repo = await _withWatch(tester);
    await tester.tap(find.text('Assign').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pw-member-search')), 'nda');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ndapewa Shikongo'));
    await tester.pumpAndSettle();
    expect(repo.calls.single, startsWith('assign:'));
    expect(find.text('Ndapewa Shikongo'), findsOneWidget);
  });

  testWidgets('shortening over assigned hours asks before removing them', (tester) async {
    final FakePrayerWatchRepository repo = await _withWatch(tester);
    repo.assignedLossOnNextGenerate = 3;
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save watch'));
    await tester.pumpAndSettle();
    expect(find.text('3 assigned people will lose their hour'), findsOneWidget);
    await tester.tap(find.text('Remove their hours'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'generate:w1:confirm=true');
  });

  testWidgets('cancelling the removal puts the watch back as it was', (tester) async {
    final FakePrayerWatchRepository repo = await _withWatch(tester);
    final PwWatchRow before = repo.watches.single;
    repo.drafts.clear();
    repo.assignedLossOnNextGenerate = 3;
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save watch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.calls.where((c) => c.startsWith('generate:')), isEmpty);
    expect(repo.drafts, hasLength(2), reason: 'the edit is saved, then the previous watch is saved back');
    final PwWatchDraft restored = repo.drafts.last;
    expect(restored.id, before.id);
    expect(restored.startsAt, before.startsAt);
    expect(restored.endsAt, before.endsAt);
    expect(restored.slotMinutes, before.slotMinutes);
    expect(restored.title, before.title);
    expect(find.text('No changes made'), findsOneWidget);
  });

  testWidgets('publishing marks the watch published', (tester) async {
    final FakePrayerWatchRepository repo = await _withWatch(tester);
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Publish with 36 open hours?'), findsOneWidget);
    await tester.tap(find.text('Publish').last);
    await tester.pumpAndSettle();
    expect(repo.calls, contains('publish:w1'));
    expect(find.text('Published'), findsWidgets);
  });

  testWidgets('live status shows on each slot', (tester) async {
    final FakePrayerWatchRepository repo = FakePrayerWatchRepository();
    final PwWatchRow w = await repo.saveWatch(
      PwWatchDraft(title: 'Weekend Watch', startsAt: DateTime(2031, 1, 3, 18), endsAt: DateTime(2031, 1, 3, 21), slotMinutes: 60),
    );
    await repo.generateSlots(w.id);
    final List<PwSlotRow> s = repo.slots[w.id]!;
    repo.states.addAll({s[0].id: PwSlotState.done, s[1].id: PwSlotState.live, s[2].id: PwSlotState.notStarted});
    await _pump(tester, repo: repo);
    await tester.tap(find.text('Weekend Watch'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Not started'), findsOneWidget);
  });
}
