import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/domain/entities/church_settings.dart';
import 'package:kingdom_platform/features/admin_console/domain/repositories/church_settings_repository.dart';

const ChurchSettings testChurchSettings = ChurchSettings(
  id: 'cs1',
  churchName: 'Awaken City Church',
  address: '123 Main St',
  email: 'hello@awakencitychurch.org',
);

/// Hand-written test double — same pattern as `FakeMinistriesRepository`.
class FakeChurchSettingsRepository implements ChurchSettingsRepository {
  FakeChurchSettingsRepository({this.failureToReturn});

  Failure? failureToReturn;
  ChurchSettings settingsToReturn = testChurchSettings;
  Map<String, dynamic>? lastUpdateData;

  @override
  Future<Result<ChurchSettings>> getChurchSettings() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(settingsToReturn);
  }

  @override
  Future<Result<void>> updateChurchSettings(Map<String, dynamic> data) async {
    lastUpdateData = data;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
