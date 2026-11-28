import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/media_server_remote_datasource.dart';

part 'media_server_provider.g.dart';

@Riverpod(keepAlive: true)
MediaServerRemoteDataSource mediaServerRemoteDataSource(Ref ref) {
  return MediaServerRemoteDataSource(ref.watch(dioClientProvider));
}
