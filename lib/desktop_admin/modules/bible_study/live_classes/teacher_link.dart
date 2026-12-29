import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:web_socket_channel/web_socket_channel.dart';

/// The teacher's room socket on the media server, written as an interface so
/// tests can stand in for it.
abstract class ClassSocket {
  Stream<Object?> get stream;
  void send(Object? data);
  Future<void> close();
}

class WsClassSocket implements ClassSocket {
  WsClassSocket(Uri uri) : _ch = WebSocketChannel.connect(uri);
  final WebSocketChannel _ch;

  @override
  Stream<Object?> get stream => _ch.stream;

  @override
  void send(Object? data) => _ch.sink.add(data);

  @override
  Future<void> close() async => _ch.sink.close();
}

/// `<media server>/api/pw/class/<id>?role=teacher&access_token=<token>`, on ws(s).
Uri teacherClassUri(String mediaServerBaseUrl, String classId, String accessToken) {
  final Uri base = Uri.parse(mediaServerBaseUrl.endsWith('/')
      ? mediaServerBaseUrl.substring(0, mediaServerBaseUrl.length - 1)
      : mediaServerBaseUrl);
  return base.replace(
    scheme: base.scheme == 'https' ? 'wss' : 'ws',
    path: '${base.path}/api/pw/class/$classId',
    queryParameters: {'role': 'teacher', 'access_token': accessToken},
  );
}

class RaisedHand {
  const RaisedHand(this.userId, this.name);
  final String userId;
  final String name;
}

/// What the room looks like to the teacher.
class TeacherClassState {
  const TeacherClassState({
    required this.live,
    required this.attendees,
    required this.hands,
    required this.names,
    this.speakerId,
    this.speakerName,
  });

  factory TeacherClassState.fromJson(Map<String, dynamic> m) => TeacherClassState(
        live: m['live'] == true,
        attendees: (m['attendees'] as num?)?.toInt() ?? 0,
        hands: [
          for (final h in (m['hands'] as List? ?? const []))
            RaisedHand((h as Map)['userId'] as String, h['name'] as String? ?? 'Member'),
        ],
        names: [for (final n in (m['names'] as List? ?? const [])) n as String],
        speakerId: m['speakerId'] as String?,
        speakerName: m['speakerName'] as String?,
      );

  final bool live;
  final int attendees;
  final List<RaisedHand> hands;
  final List<String> names;
  final String? speakerId;
  final String? speakerName;
}

/// Holds the teacher's place in the class room: room state in, the speaking
/// member's voice in (20 ms frames), start/accept/lower/end out. Comes back by
/// itself after a drop; the server keeps the class for a minute meanwhile.
class TeacherLink {
  TeacherLink({
    required this.uri,
    required this.onState,
    required this.onAudio,
    required this.onEnded,
    this.onConnection,
    this.uriBuilder,
    ClassSocket Function(Uri uri)? connect,
    this.retryDelay = const Duration(seconds: 1),
  }) : _connect = connect ?? WsClassSocket.new;

  final Uri uri;

  /// Builds the address fresh on every (re)connect, so a refreshed sign-in
  /// token is used; [uri] when absent.
  final Uri Function()? uriBuilder;
  final void Function(TeacherClassState state) onState;
  final void Function(Uint8List frame) onAudio;
  final void Function() onEnded;

  /// True once the room answers, false when the connection drops.
  // ignore: avoid_positional_boolean_parameters
  final void Function(bool connected)? onConnection;
  final Duration retryDelay;
  final ClassSocket Function(Uri uri) _connect;

  ClassSocket? _socket;
  StreamSubscription<Object?>? _sub;
  Timer? _retry;
  int _attempt = 0;
  bool _closed = false;
  bool _connected = false;

  void open() {
    _closed = false;
    _dial();
  }

  void _dial() {
    if (_closed) return;
    final ClassSocket s;
    try {
      s = _connect(uriBuilder?.call() ?? uri);
    } on Object {
      _dropped();
      return;
    }
    _socket = s;
    _sub = s.stream.listen(_onData, onDone: _dropped, onError: (_) => _dropped(), cancelOnError: true);
  }

  void _onData(Object? data) {
    if (!_connected) {
      _connected = true;
      _attempt = 0;
      onConnection?.call(true);
    }
    if (data is List<int>) {
      onAudio(data is Uint8List ? data : Uint8List.fromList(data));
      return;
    }
    if (data is! String) return;
    final Object? msg;
    try {
      msg = jsonDecode(data);
    } on FormatException {
      return;
    }
    if (msg is! Map<String, dynamic>) return;
    switch (msg['type']) {
      case 'state':
        onState(TeacherClassState.fromJson(msg));
      case 'ended':
        onEnded();
    }
  }

  void _dropped() {
    unawaited(_sub?.cancel());
    _sub = null;
    _socket = null;
    if (_closed) return;
    if (_connected || _attempt == 0) onConnection?.call(false);
    _connected = false;
    final int factor = 1 << (_attempt < 4 ? _attempt : 4);
    _attempt++;
    _retry = Timer(retryDelay * factor, _dial);
  }

  void _send(Map<String, Object?> msg) => _socket?.send(jsonEncode(msg));

  void start() => _send({'type': 'start'});
  void accept(String userId) => _send({'type': 'accept', 'userId': userId});
  void lower(String userId) => _send({'type': 'lower', 'userId': userId});
  void end() => _send({'type': 'end'});

  Future<void> close() async {
    _closed = true;
    _retry?.cancel();
    await _sub?.cancel();
    _sub = null;
    final ClassSocket? s = _socket;
    _socket = null;
    await s?.close();
  }
}
