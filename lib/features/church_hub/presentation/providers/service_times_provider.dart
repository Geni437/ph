import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/service_time.dart';

part 'service_times_provider.g.dart';

@riverpod
Future<List<ServiceTime>> serviceTimes(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getServiceTimes();
  return result.fold((failure) => throw failure, (data) => data);
}
