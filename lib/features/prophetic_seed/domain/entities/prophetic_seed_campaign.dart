import 'package:freezed_annotation/freezed_annotation.dart';

part 'prophetic_seed_campaign.freezed.dart';

/// `prophetic_seed_campaign` is a singleton row (see migration
/// 00068_create_prophetic_seed_campaign.sql) — admin-editable content for
/// the "My Prophetic Seed" campaign screen, replacing what used to be
/// hardcoded strings in `PropheticSeedScreen`.
@freezed
sealed class PropheticSeedCampaign with _$PropheticSeedCampaign {
  const factory PropheticSeedCampaign({
    required String heroTitle,
    required String heroSubtitle,
    required String themeScriptureReference,
    required String themeScriptureText,
    String? serviceDate,
    String? serviceTime,
  }) = _PropheticSeedCampaign;
}
