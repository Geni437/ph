import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';

/// A weekend prayer watch as the office sees it.
class PwWatchRow {
  const PwWatchRow({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.slotMinutes,
    this.focus,
    this.published = false,
  });

  final String id;
  final String title;
  final String? focus;
  final DateTime startsAt;
  final DateTime endsAt;
  final int slotMinutes;
  final bool published;

  PwWatchRow copyWith({bool? published}) => PwWatchRow(
    id: id,
    title: title,
    focus: focus,
    startsAt: startsAt,
    endsAt: endsAt,
    slotMinutes: slotMinutes,
    published: published ?? this.published,
  );
}

class PwWatchDraft {
  const PwWatchDraft({
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.slotMinutes,
    this.id,
    this.focus,
  });

  final String? id;
  final String title;
  final String? focus;
  final DateTime startsAt;
  final DateTime endsAt;
  final int slotMinutes;
}

class PwMember {
  const PwMember({required this.id, required this.name});
  final String id;
  final String name;
}

class PwSlotRow {
  const PwSlotRow({required this.id, required this.startsAt, required this.endsAt, this.member, this.points = const []});

  final String id;
  final DateTime startsAt;
  final DateTime endsAt;
  final PwMember? member;
  final List<String> points;

  PwSlotRow copyWith({PwMember? member, bool clearMember = false, List<String>? points}) => PwSlotRow(
    id: id,
    startsAt: startsAt,
    endsAt: endsAt,
    member: clearMember ? null : (member ?? this.member),
    points: points ?? this.points,
  );
}

enum PwSlotState {
  upcoming('Upcoming'),
  live('Live'),
  notStarted('Not started'),
  done('Done'),
  dropped('Dropped');

  const PwSlotState(this.label);
  final String label;

  static PwSlotState parse(String s) => switch (s) {
    'live' => live,
    'not_started' => notStarted,
    'done' => done,
    'dropped' => dropped,
    _ => upcoming,
  };
}

/// Thrown when regenerating slots would remove hours already given to people.
class AssignedSlotsException implements Exception {
  const AssignedSlotsException(this.count);
  final int count;
}

/// The night watches: 18-21 first, 21-24 second, 00-03 third, 03-06 fourth.
String nightWatchTitle(DateTime localStart) {
  final int h = localStart.hour;
  if (h >= 18 && h < 21) return 'First watch';
  if (h >= 21) return 'Second watch';
  if (h < 3) return 'Third watch';
  if (h < 6) return 'Fourth watch';
  return 'Day';
}

abstract class PrayerWatchRepository {
  Future<List<PwWatchRow>> listWatches();
  Future<PwWatchRow> saveWatch(PwWatchDraft draft);
  Future<int> generateSlots(String watchId, {bool confirm = false});
  Future<List<PwSlotRow>> slotsOf(String watchId);
  Future<void> assign(String slotId, PwMember? member);
  Future<List<PwMember>> searchMembers(String query);
  Future<void> savePoints(String slotId, List<String> points);
  Future<void> publish(String watchId);
  Future<Map<String, PwSlotState>> status(String watchId);
}

class SupabasePrayerWatchRepository implements PrayerWatchRepository {
  SupabasePrayerWatchRepository(this._db);
  final SupabaseClient _db;

  PwWatchRow _watch(Map<String, dynamic> r) => PwWatchRow(
    id: r['id'] as String,
    title: r['title'] as String,
    focus: r['focus'] as String?,
    startsAt: DateTime.parse(r['starts_at'] as String).toLocal(),
    endsAt: DateTime.parse(r['ends_at'] as String).toLocal(),
    slotMinutes: r['slot_minutes'] as int,
    published: r['status'] == 'published',
  );

  @override
  Future<List<PwWatchRow>> listWatches() async {
    final List<dynamic> rows = await _db.from('pw_watches').select().order('starts_at', ascending: false);
    return rows.map((r) => _watch(r as Map<String, dynamic>)).toList();
  }

  @override
  Future<PwWatchRow> saveWatch(PwWatchDraft d) async {
    final Map<String, dynamic> values = {
      'title': d.title.trim(),
      'focus': (d.focus?.trim().isEmpty ?? true) ? null : d.focus!.trim(),
      'starts_at': d.startsAt.toUtc().toIso8601String(),
      'ends_at': d.endsAt.toUtc().toIso8601String(),
      'slot_minutes': d.slotMinutes,
    };
    final Map<String, dynamic> row = d.id == null
        ? await _db.from('pw_watches').insert({...values, 'created_by': _db.auth.currentUser?.id}).select().single()
        : await _db.from('pw_watches').update(values).eq('id', d.id!).select().single();
    return _watch(row);
  }

  @override
  Future<int> generateSlots(String watchId, {bool confirm = false}) async {
    try {
      return await _db.rpc<int>('pw_generate_slots', params: {'p_watch': watchId, 'p_confirm': confirm});
    } on PostgrestException catch (e) {
      final RegExpMatch? m = RegExp(r'assigned slots would be removed: (\d+)').firstMatch(e.message);
      if (m != null) throw AssignedSlotsException(int.parse(m.group(1)!));
      rethrow;
    }
  }

  @override
  Future<List<PwSlotRow>> slotsOf(String watchId) async {
    final List<dynamic> rows = await _db
        .from('pw_slots')
        .select('id, starts_at, ends_at, member_id, profiles(display_name), pw_prayer_points(position, body)')
        .eq('watch_id', watchId)
        .order('starts_at');
    return rows.map((raw) {
      final Map<String, dynamic> r = raw as Map<String, dynamic>;
      final List<dynamic> pts = (r['pw_prayer_points'] as List<dynamic>? ?? [])
        ..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
      final String? memberId = r['member_id'] as String?;
      return PwSlotRow(
        id: r['id'] as String,
        startsAt: DateTime.parse(r['starts_at'] as String).toLocal(),
        endsAt: DateTime.parse(r['ends_at'] as String).toLocal(),
        member: memberId == null
            ? null
            : PwMember(id: memberId, name: (r['profiles'] as Map<String, dynamic>?)?['display_name'] as String? ?? 'Member'),
        points: pts.map((p) => p['body'] as String).toList(),
      );
    }).toList();
  }

  @override
  Future<void> assign(String slotId, PwMember? member) =>
      _db.from('pw_slots').update({'member_id': member?.id}).eq('id', slotId);

  @override
  Future<List<PwMember>> searchMembers(String query) async {
    final String q = query.trim().replaceAll(RegExp(r'[%_,()]'), '');
    if (q.isEmpty) return const [];
    final List<dynamic> rows = await _db
        .from('profiles')
        .select('id, display_name')
        .ilike('display_name', '%$q%')
        .order('display_name')
        .limit(20);
    return rows.map((r) => PwMember(id: r['id'] as String, name: r['display_name'] as String)).toList();
  }

  @override
  Future<void> savePoints(String slotId, List<String> points) async {
    await _db.from('pw_prayer_points').delete().eq('slot_id', slotId);
    final List<String> clean = points.map((p) => p.trim()).where((p) => p.isNotEmpty).take(10).toList();
    if (clean.isEmpty) return;
    await _db.from('pw_prayer_points').insert([
      for (int i = 0; i < clean.length; i++)
        {'slot_id': slotId, 'position': i, 'body': clean[i].length > 200 ? clean[i].substring(0, 200) : clean[i]},
    ]);
  }

  @override
  Future<void> publish(String watchId) => _db.from('pw_watches').update({'status': 'published'}).eq('id', watchId);

  @override
  Future<Map<String, PwSlotState>> status(String watchId) async {
    final String? token = _db.auth.currentSession?.accessToken;
    if (token == null || Env.mediaServerBaseUrl.isEmpty) return const {};
    final Response<Map<String, dynamic>> res = await Dio(
      BaseOptions(connectTimeout: const Duration(seconds: 8), receiveTimeout: const Duration(seconds: 8)),
    ).get<Map<String, dynamic>>(
      '${Env.mediaServerBaseUrl}/api/pw/watch/$watchId/status',
      options: Options(headers: {'authorization': 'Bearer $token'}, validateStatus: (_) => true),
    );
    if (res.statusCode != 200 || res.data == null) return const {};
    final List<dynamic> slots = res.data!['slots'] as List<dynamic>;
    return {for (final dynamic s in slots) s['slotId'] as String: PwSlotState.parse(s['state'] as String)};
  }
}

final Provider<PrayerWatchRepository> prayerWatchRepositoryProvider = Provider<PrayerWatchRepository>(
  (ref) => SupabasePrayerWatchRepository(Supabase.instance.client),
);
