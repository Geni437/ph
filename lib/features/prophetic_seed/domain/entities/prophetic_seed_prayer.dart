import 'package:freezed_annotation/freezed_annotation.dart';

part 'prophetic_seed_prayer.freezed.dart';

/// One row from `prophetic_seed_prayers` — admin-only read (see migration
/// 00067's `seed_prayers_select_own_or_admin` policy). Members never see
/// this list; it exists purely for admin review.
@freezed
sealed class PropheticSeedPrayer with _$PropheticSeedPrayer {
  const factory PropheticSeedPrayer({
    required String id,
    required String category,
    required String prayerText,
    required bool keepPrivate,
    required DateTime createdAt,
  }) = _PropheticSeedPrayer;
}
