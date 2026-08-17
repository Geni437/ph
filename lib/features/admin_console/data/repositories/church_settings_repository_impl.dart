import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/church_settings.dart';
import '../../domain/repositories/church_settings_repository.dart';
import '../datasources/church_settings_remote_datasource.dart';

part 'church_settings_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class ChurchSettingsRepositoryImpl implements ChurchSettingsRepository {
  ChurchSettingsRepositoryImpl(this._dataSource);

  final ChurchSettingsRemoteDataSource? _dataSource;

  @override
  Future<Result<ChurchSettings>> getChurchSettings() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getChurchSettingsRow();
      return Result.success(_settingsFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateChurchSettings(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateChurchSettingsRow(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  ChurchSettings _settingsFromRow(Map<String, dynamic> row) {
    return ChurchSettings(
      id: row['id'] as String,
      churchName: row['church_name'] as String,
      address: row['address'] as String?,
      phone: row['phone'] as String?,
      email: row['email'] as String?,
      websiteUrl: row['website_url'] as String?,
      facebookUrl: row['facebook_url'] as String?,
      instagramUrl: row['instagram_url'] as String?,
      youtubeUrl: row['youtube_url'] as String?,
      aboutText: row['about_text'] as String?,
      logoUrl: row['logo_url'] as String?,
    );
  }
}

@riverpod
ChurchSettingsRepository churchSettingsRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return ChurchSettingsRepositoryImpl(
    client == null ? null : ChurchSettingsRemoteDataSource(client),
  );
}
