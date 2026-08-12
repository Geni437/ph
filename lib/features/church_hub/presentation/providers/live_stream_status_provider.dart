import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/live_stream_status.dart';

part 'live_stream_status_provider.g.dart';

@riverpod
Future<LiveStreamStatus> liveStreamStatus(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getLiveStreamStatus();
  return result.fold((failure) => throw failure, (data) => data);
}
