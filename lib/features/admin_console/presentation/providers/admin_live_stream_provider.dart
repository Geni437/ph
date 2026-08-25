import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import '../../../church_hub/domain/entities/live_stream_status.dart';
import '../../../church_hub/domain/entities/live_tv_program.dart';
import '../../../church_hub/domain/entities/service_time.dart';

part 'admin_live_stream_provider.g.dart';

@riverpod
Future<LiveStreamStatus> adminLiveStreamStatus(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getLiveStreamStatus();
  return result.fold((failure) => throw failure, (data) => data);
}

/// Every service time regardless of active state — unlike
/// `getServiceTimes()`, which only returns active ones for the member
/// dashboard.
@riverpod
Future<List<ServiceTime>> adminServiceTimes(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAllServiceTimes();
  return result.fold((failure) => throw failure, (data) => data);
}

/// Every program slot regardless of active state — unlike
/// `liveTvProgramsProvider`, which only returns active ones for the
/// member-facing program guide.
@riverpod
Future<List<LiveTvProgram>> adminLiveTvPrograms(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAllLiveTvPrograms();
  return result.fold((failure) => throw failure, (data) => data);
}
