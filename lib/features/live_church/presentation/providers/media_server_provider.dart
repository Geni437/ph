import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/media_server_remote_datasource.dart';
import '../../domain/entities/hosted_playback.dart';
import '../../domain/entities/radio.dart';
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

@riverpod
Future<List<RadioScheduleEntry>> radioSchedule(Ref ref) {
  return ref.watch(mediaServerRemoteDataSourceProvider).listRadioSchedule();
}

/// What's on the radio now; refreshed every 15 s while watched.
@riverpod
Future<RadioNow> radioNow(Ref ref) async {
  final timer = Timer(const Duration(seconds: 15), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(mediaServerRemoteDataSourceProvider).getRadioNow();
}

/// The radio studio's "play next" queue; refreshed every 15 s while watched.
@riverpod
Future<List<RadioQueueEntry>> radioQueue(Ref ref) async {
  final timer = Timer(const Duration(seconds: 15), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(mediaServerRemoteDataSourceProvider).listRadioQueue();
}

/// The TV playlist's sections, in playing order.
@riverpod
Future<List<TvSection>> tvSections(Ref ref) {
  return ref.watch(mediaServerRemoteDataSourceProvider).fetchTvSections();
}

/// What the TV playlist airs on [day] (pass a local midnight).
@riverpod
Future<List<PlaylistBlock>> tvPlan(Ref ref, DateTime day) {
  return ref.watch(mediaServerRemoteDataSourceProvider).fetchTvPlan(day);
}
