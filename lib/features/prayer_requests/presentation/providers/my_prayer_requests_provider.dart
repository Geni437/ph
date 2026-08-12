import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/prayer_requests_repository_impl.dart';
import '../../domain/entities/prayer_request.dart';

part 'my_prayer_requests_provider.g.dart';

@riverpod
Future<List<PrayerRequest>> myPrayerRequests(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(prayerRequestsRepositoryProvider);
  final result = await repository.getMyPrayerRequests(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
