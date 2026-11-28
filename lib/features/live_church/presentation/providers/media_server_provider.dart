import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/media_server_remote_datasource.dart';
import '../../domain/entities/hosted_playback.dart';
import '../../domain/entities/tv_channel.dart';

part 'media_server_provider.g.dart';

@Riverpod(keepAlive: true)
MediaServerRemoteDataSource mediaServerRemoteDataSource(Ref ref) {
  return MediaServerRemoteDataSource(ref.watch(dioClientProvider));
}

@riverpod
Future<List<MediaServerItem>> mediaServerItems(Ref ref) {
  return ref.watch(mediaServerRemoteDataSourceProvider).listMediaItems();
}

@riverpod
Future<HostedPlayback> hostedPlayback(Ref ref, String url) {
  return ref.watch(mediaServerRemoteDataSourceProvider).resolvePlayback(url);
}

@riverpod
Future<List<TvScheduleEntry>> tvSchedule(Ref ref) {
  return ref.watch(mediaServerRemoteDataSourceProvider).listTvSchedule();
}
