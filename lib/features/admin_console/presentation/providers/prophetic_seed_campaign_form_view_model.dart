import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../prophetic_seed/presentation/providers/prophetic_seed_campaign_provider.dart';
import '../../data/repositories/prophetic_seed_admin_repository_impl.dart';
import 'admin_prophetic_seed_provider.dart';

part 'prophetic_seed_campaign_form_view_model.g.dart';

/// `prophetic_seed_campaign` is a singleton row — this view model only
/// ever updates it, the same "no id needed" reasoning
/// `ChurchSettingsFormViewModel` uses.
@riverpod
class PropheticSeedCampaignFormViewModel
    extends _$PropheticSeedCampaignFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    final repository = ref.read(propheticSeedAdminRepositoryProvider);
    final result = await repository.updateCampaign(data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(adminPropheticSeedCampaignProvider)
        ..invalidate(propheticSeedCampaignProvider);
    }
  }
}
