import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import '../../domain/entities/ministry_member.dart';

part 'ministry_members_provider.g.dart';

/// Leader-only in practice — RLS returns rows only when the caller
/// actually leads this ministry (or is an admin); a non-leader gets an
/// empty list back, not an error. Family-keyed by `ministryId`.
@riverpod
Future<List<MinistryMember>> ministryMembers(
  Ref ref,
  String ministryId,
) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMinistryMembers(ministryId);
  return result.fold((failure) => throw failure, (data) => data);
}
