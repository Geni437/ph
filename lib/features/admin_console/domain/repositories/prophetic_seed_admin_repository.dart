import '../../../../core/error/result.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_campaign.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_prayer.dart';

abstract class PropheticSeedAdminRepository {
  Future<Result<PropheticSeedCampaign>> getCampaign();

  /// `prophetic_seed_campaign` is a singleton row — this only ever
  /// updates it, the same "no id needed" reasoning
  /// `updateChurchSettings` uses.
  Future<Result<void>> updateCampaign(Map<String, dynamic> data);

  Future<Result<List<PropheticSeedPrayer>>> getPrayers();
}
