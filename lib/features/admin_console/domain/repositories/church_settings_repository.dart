import '../../../../core/error/result.dart';
import '../entities/church_settings.dart';

abstract class ChurchSettingsRepository {
  Future<Result<ChurchSettings>> getChurchSettings();

  /// `church_settings` is a singleton row — this only ever updates it,
  /// the same "no id needed" reasoning `updateLiveStreamStatus` uses.
  Future<Result<void>> updateChurchSettings(Map<String, dynamic> data);
}
