import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/widgets/media_item_actions.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_upload.dart';

void main() {
  final RequestOptions request = RequestOptions(path: '/uploads/x');

  test('a paused upload says to resume it once the connection is back', () {
    final cause = DioException.connectionError(requestOptions: request, reason: 'reset');
    expect(mediaErrorMessage(MediaUploadPaused('id', cause)), 'Upload paused. Resume it when the connection is back.');
  });

  test('one paused by a refused token says so instead', () {
    final cause = DioException.badResponse(
      statusCode: 401,
      requestOptions: request,
      response: Response<void>(requestOptions: request, statusCode: 401),
    );
    expect(mediaErrorMessage(MediaUploadPaused('id', cause)), contains('refused'));
  });
}
