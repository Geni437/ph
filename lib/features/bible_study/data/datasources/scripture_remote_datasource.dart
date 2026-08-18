import 'package:dio/dio.dart';

/// Wraps the free, keyless bible-api.com — returns real, numbered verse
/// text for a plain-English reference (e.g. "Matthew 7", "John 3:16").
/// Defaults to the World English Bible (public domain), the same
/// translation the service defaults to when no `?translation=` is given.
class ScriptureRemoteDataSource {
  ScriptureRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getPassageJson(String reference) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://bible-api.com/${Uri.encodeComponent(reference)}',
    );
    return response.data!;
  }
}
