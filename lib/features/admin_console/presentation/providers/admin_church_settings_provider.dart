import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_settings_repository_impl.dart';
import '../../domain/entities/church_settings.dart';

part 'admin_church_settings_provider.g.dart';

@riverpod
Future<ChurchSettings> adminChurchSettings(Ref ref) async {
  final repository = ref.watch(churchSettingsRepositoryProvider);
  final result = await repository.getChurchSettings();
  return result.fold((failure) => throw failure, (data) => data);
}
