import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/widgets/media_upload_status.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';

void main() {
  const MediaServerItem item = MediaServerItem(id: 'v1', title: 'Talk', contentType: 'other', status: 'processing');
  MediaUpload at(MediaUploadPhase phase, double progress) =>
      MediaUpload(mediaItemId: 'v1', title: 'Talk', phase: phase, progress: progress);

  test('each stage of an upload reads plainly', () {
    expect(mediaUploadLine(item, at(MediaUploadPhase.waiting, 0)), 'Waiting to upload');
    expect(mediaUploadLine(item, at(MediaUploadPhase.compressing, 0.37)), 'Making it smaller 37%');
    expect(mediaUploadLine(item, at(MediaUploadPhase.sending, 0.5)), 'Uploading 50%');
    expect(mediaUploadLine(item, at(MediaUploadPhase.paused, 0.4)), 'Upload paused at 40%');
    expect(mediaUploadLine(item, null), "Upload didn't finish");
  });
}
