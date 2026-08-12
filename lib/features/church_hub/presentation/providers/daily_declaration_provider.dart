import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/daily_content.dart';

part 'daily_declaration_provider.g.dart';

@riverpod
Future<DailyContent?> dailyDeclaration(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getDailyDeclaration();
  return result.fold((failure) => throw failure, (data) => data);
}
