import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_campaign.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_prayer.dart';
import '../../data/repositories/prophetic_seed_admin_repository_impl.dart';

part 'admin_prophetic_seed_provider.g.dart';

@riverpod
Future<PropheticSeedCampaign> adminPropheticSeedCampaign(Ref ref) async {
  final repository = ref.watch(propheticSeedAdminRepositoryProvider);
  final result = await repository.getCampaign();
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<PropheticSeedPrayer>> adminPropheticSeedPrayers(Ref ref) async {
  final repository = ref.watch(propheticSeedAdminRepositoryProvider);
  final result = await repository.getPrayers();
  return result.fold((failure) => throw failure, (data) => data);
}
