import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import '../../domain/entities/ministry_membership.dart';

part 'my_membership_provider.g.dart';

/// The signed-in user's own membership/request for one ministry — null
/// if they've never requested to join (or have since left/been removed).
/// Family-keyed by `ministryId` since a screen may show several
/// ministries' membership state independently.
@riverpod
Future<MinistryMembership?> myMembership(Ref ref, String ministryId) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMyMembership(
    userId: userId,
    ministryId: ministryId,
  );
  return result.fold((failure) => throw failure, (data) => data);
}
