import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/teacher_link.dart';

class FakeSocket implements ClassSocket {
  final StreamController<Object?> incoming = StreamController<Object?>();
  final List<Object?> sent = [];
  bool closed = false;

  @override
  Stream<Object?> get stream => incoming.stream;

  @override
  void send(Object? data) => sent.add(data);

  @override
  Future<void> close() async => closed = true;

  List<Map<String, dynamic>> get json => sent.whereType<String>().map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
}

void main() {
  test('the teacher socket address carries the role and token', () {
    final Uri u = teacherClassUri('https://media.example.org', 'abc', 'tok');
    expect(u.toString(), 'wss://media.example.org/api/pw/class/abc?role=teacher&access_token=tok');
    expect(teacherClassUri('http://10.0.0.2:3000/', 'abc', 't').scheme, 'ws');
  });

  test('state, hands, voice frames and the end reach the teacher', () async {
    final FakeSocket s = FakeSocket();
    final List<TeacherClassState> states = [];
    final List<Uint8List> frames = [];
    bool ended = false;
    final TeacherLink link = TeacherLink(
      uri: Uri.parse('wss://x/api/pw/class/abc'),
      connect: (_) => s,
      onState: states.add,
      onAudio: frames.add,
      onEnded: () => ended = true,
    )..open();
    s.incoming.add(jsonEncode({
      'type': 'state', 'live': true, 'speakerId': 'u2', 'speakerName': 'Ruth',
      'attendees': 3, 'hands': [{'userId': 'u1', 'name': 'Naomi'}], 'names': ['Naomi', 'Ruth', 'Boaz'],
    }));
    s.incoming.add(Uint8List(640));
    s.incoming.add(jsonEncode({'type': 'ended'}));
    await Future<void>.delayed(Duration.zero);
    expect(states.single.live, isTrue);
    expect(states.single.hands.single.name, 'Naomi');
    expect(states.single.speakerName, 'Ruth');
    expect(states.single.names, hasLength(3));
    expect(frames.single, hasLength(640));
    expect(ended, isTrue);
    await link.close();
  });

  test('start, accept, lower and end are sent as the server expects', () async {
    final FakeSocket s = FakeSocket();
    final TeacherLink link = TeacherLink(uri: Uri.parse('wss://x'), connect: (_) => s, onState: (_) {}, onAudio: (_) {}, onEnded: () {})
      ..open()
      ..start()
      ..accept('u1')
      ..lower('u1')
      ..end();
    expect(s.json, [
      {'type': 'start'},
      {'type': 'accept', 'userId': 'u1'},
      {'type': 'lower', 'userId': 'u1'},
      {'type': 'end'},
    ]);
    await link.close();
    expect(s.closed, isTrue);
  });

  test('a dropped connection comes back and says so, a closed link stays closed', () async {
    final List<FakeSocket> made = [];
    final List<bool> connected = [];
    final TeacherLink link = TeacherLink(
      uri: Uri.parse('wss://x'),
      connect: (_) => (made..add(FakeSocket())).last,
      onState: (_) {}, onAudio: (_) {}, onEnded: () {},
      onConnection: connected.add,
      retryDelay: const Duration(milliseconds: 10),
    )..open();
    await made.first.incoming.close();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(connected.first, isFalse);
    expect(made, hasLength(2));
    made[1].incoming.add(jsonEncode({'type': 'state', 'live': false, 'attendees': 0, 'hands': <Object>[], 'names': <String>[]}));
    await Future<void>.delayed(Duration.zero);
    expect(connected.last, isTrue);
    await link.close();
    await made[1].incoming.close();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(made, hasLength(2));
  });

  test('the link hands the server a fresh sign-in now and then', () async {
    final FakeSocket s = FakeSocket();
    int n = 0;
    final TeacherLink link = TeacherLink(
      uri: Uri.parse('wss://x'), connect: (_) => s,
      onState: (_) {}, onAudio: (_) {}, onEnded: () {},
      token: () => 'tok${++n}',
      tokenEvery: const Duration(milliseconds: 20),
    )..open();
    s.incoming.add(jsonEncode({'type': 'state', 'live': false, 'attendees': 0, 'hands': <Object>[], 'names': <String>[]}));
    await Future<void>.delayed(const Duration(milliseconds: 70));
    final tokens = s.json.where((m) => m['type'] == 'token').map((m) => m['token']).toList();
    expect(tokens.length, greaterThanOrEqualTo(2));
    expect(tokens.first, 'tok1');
    await link.close();
  });

  test('after the class ends the link stops coming back', () async {
    final List<FakeSocket> made = [];
    final TeacherLink link = TeacherLink(
      uri: Uri.parse('wss://x'), connect: (_) => (made..add(FakeSocket())).last,
      onState: (_) {}, onAudio: (_) {}, onEnded: () {},
      retryDelay: const Duration(milliseconds: 10),
    )..open();
    made.first.incoming.add(jsonEncode({'type': 'ended'}));
    await made.first.incoming.close();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(made, hasLength(1));
    await link.close();
  });
}
