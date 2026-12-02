// Puts this PC's microphone on the radio through the admin app's own
// RadioMicBroadcaster, against a running media server (local dev stack or
// the real one), and reports what GET /api/radio/now says. Usage:
//   dart run tool/radio_mic_check.dart <api base url> [admin token]
import 'dart:convert';
import 'dart:io';

import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';

Future<Map<String, dynamic>> _json(HttpClient http, String method, Uri uri, {String? token, Object? body}) async {
  final HttpClientRequest request = await http.openUrl(method, uri);
  if (token != null) request.headers.set('authorization', 'Bearer $token');
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final HttpClientResponse response = await request.close();
  return jsonDecode(await response.transform(utf8.decoder).join()) as Map<String, dynamic>;
}

Future<void> main(List<String> args) async {
  final String api = args.first;
  final String? token = args.length > 1 ? args[1] : null;
  final HttpClient http = HttpClient();

  final List<RadioInput> inputs = await RadioMicBroadcaster.listInputs();
  final String want = Platform.environment['RADIO_INPUT'] ?? 'Microphone';
  final RadioInput input = inputs.firstWhere((i) => i.name.contains(want), orElse: () => inputs.first);
  stdout.writeln('input: ${input.name}');

  final Map<String, dynamic> target = await _json(http, 'POST', Uri.parse('$api/api/live/publish-url'), token: token, body: {'streamKey': 'radio'});
  stdout.writeln('publishing over ${target['wsUrl'] != null ? 'WebSocket' : 'RTMP'}');

  String? ended;
  final broadcaster = RadioMicBroadcaster(onEnded: (why) => ended = why);
  await broadcaster.start(input, RadioPublishTarget(rtmpUrl: target['rtmpUrl'] as String, wsUrl: target['wsUrl'] as String?));

  Future<String> kind() async => (await _json(http, 'GET', Uri.parse('$api/api/radio/now')))['kind'] as String;
  String now = '';
  for (int i = 0; i < 30 && now != 'live'; i++) {
    await Future<void>.delayed(const Duration(seconds: 1));
    now = await kind();
  }
  // Stay on air a while so real sound reaches the station.
  await Future<void>.delayed(const Duration(seconds: 12));
  stdout.writeln(now == 'live' ? 'ok   microphone is on air (sent ${broadcaster.bytesSent} bytes)' : 'FAIL station says $now (ended: $ended)');
  await broadcaster.stop();
  String after = '';
  for (int i = 0; i < 30 && (after == '' || after == 'live'); i++) {
    await Future<void>.delayed(const Duration(seconds: 1));
    after = await kind();
  }
  stdout.writeln(after != 'live' ? 'ok   ended: station back to $after' : 'FAIL station still live');
  http.close();
  exit(now == 'live' && after != 'live' ? 0 : 1);
}
