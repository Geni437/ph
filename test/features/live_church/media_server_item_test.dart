import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';

Map<String, dynamic> _json([Map<String, dynamic> extra = const {}]) => {
  'id': 'a',
  'title': 'Sunday sermon',
  'content_type': 'sermon',
  'status': 'ready',
  ...extra,
};

void main() {
  test('fromJson reads speech_cleanup', () {
    expect(MediaServerItem.fromJson(_json({'speech_cleanup': true})).speechCleanup, isTrue);
  });

  test('speech_cleanup defaults to false when the server predates it', () {
    expect(MediaServerItem.fromJson(_json()).speechCleanup, isFalse);
  });
}
