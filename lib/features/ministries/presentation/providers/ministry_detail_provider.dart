import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import '../../domain/entities/ministry.dart';

part 'ministry_detail_provider.g.dart';

@riverpod
Future<Ministry> ministryDetail(Ref ref, String ministryId) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMinistry(ministryId);
  return result.fold((failure) => throw failure, (data) => data);
}
