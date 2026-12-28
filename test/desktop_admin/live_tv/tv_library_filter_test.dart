import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/live_tv/tv_channel_tab.dart';

void main() {
  test('the TV library offers videos meant for TV, not radio or Academy items', () {
    expect(showsInTvLibrary('sermon'), isTrue);
    expect(showsInTvLibrary('tv_filler'), isTrue);
    expect(showsInTvLibrary('other'), isTrue);
    expect(showsInTvLibrary('radio_track'), isFalse);
    expect(showsInTvLibrary('jingle'), isFalse);
    expect(showsInTvLibrary('study'), isFalse);
  });
}
