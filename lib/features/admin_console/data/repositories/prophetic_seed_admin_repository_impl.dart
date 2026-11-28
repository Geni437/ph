import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_campaign.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_prayer.dart';
import '../../domain/repositories/prophetic_seed_admin_repository.dart';
import '../datasources/prophetic_seed_admin_remote_datasource.dart';

part 'prophetic_seed_admin_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class PropheticSeedAdminRepositoryImpl implements PropheticSeedAdminRepository {
  PropheticSeedAdminRepositoryImpl(this._dataSource);

  final PropheticSeedAdminRemoteDataSource? _dataSource;

  @override
  Future<Result<PropheticSeedCampaign>> getCampaign() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getCampaignRow();
      return Result.success(_campaignFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateCampaign(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateCampaignRow(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<PropheticSeedPrayer>>> getPrayers() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getPrayerRows();
      return Result.success(rows.map(_prayerFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  PropheticSeedCampaign _campaignFromRow(Map<String, dynamic> row) {
    return PropheticSeedCampaign(
      heroTitle: row['hero_title'] as String,
      heroSubtitle: row['hero_subtitle'] as String,
      themeScriptureReference: row['theme_scripture_reference'] as String,
      themeScriptureText: row['theme_scripture_text'] as String,
      serviceDate: row['service_date'] as String?,
      serviceTime: row['service_time'] as String?,
    );
  }

  PropheticSeedPrayer _prayerFromRow(Map<String, dynamic> row) {
    return PropheticSeedPrayer(
      id: row['id'] as String,
      category: row['category'] as String,
      prayerText: row['prayer_text'] as String,
      keepPrivate: row['keep_private'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

@riverpod
PropheticSeedAdminRepository propheticSeedAdminRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return PropheticSeedAdminRepositoryImpl(
    client == null ? null : PropheticSeedAdminRemoteDataSource(client),
  );
}
