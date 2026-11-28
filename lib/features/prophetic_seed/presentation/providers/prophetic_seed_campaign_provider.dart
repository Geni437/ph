import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/prophetic_seed_campaign.dart';

part 'prophetic_seed_campaign_provider.g.dart';

/// Reads the singleton `prophetic_seed_campaign` row. `PropheticSeedScreen`
/// falls back to its own hardcoded copy on loading/error rather than
/// blocking the whole screen on this one query.
@riverpod
Future<PropheticSeedCampaign> propheticSeedCampaign(Ref ref) async {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    throw StateError('Backend is not configured.');
  }
  final row = await client.from('prophetic_seed_campaign').select().single();
  return PropheticSeedCampaign(
    heroTitle: row['hero_title'] as String,
    heroSubtitle: row['hero_subtitle'] as String,
    themeScriptureReference: row['theme_scripture_reference'] as String,
    themeScriptureText: row['theme_scripture_text'] as String,
    serviceDate: row['service_date'] as String?,
    serviceTime: row['service_time'] as String?,
  );
}
