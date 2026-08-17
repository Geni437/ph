import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_repository_impl.dart';
import '../../domain/entities/admin_gift.dart';

part 'all_gifts_provider.g.dart';

/// Admin-only in practice — RLS (`gifts_admin_select`) returns every
/// member's gifts to an admin, an empty list to anyone else.
@riverpod
Future<List<AdminGift>> allGifts(Ref ref) async {
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getAllGifts();
  return result.fold((failure) => throw failure, (data) => data);
}
