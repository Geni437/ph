import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/daily_content.dart';

part 'daily_declaration_provider.g.dart';

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).
@riverpod
Future<DailyContent?> dailyDeclaration(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final cache = ref.watch(localCacheStoreProvider);
  return staleWhileRevalidate<DailyContent?>(
    cache: cache,
    key: 'cache.dailyDeclaration',
    fetchFresh: () async {
      final result = await repository.getDailyDeclaration();
      return result.fold((failure) => throw failure, (data) => data);
    },
    fromJson: (json) =>
        json == null ? null : _dailyContentFromJson(json as Map<String, dynamic>),
    toJson: (value) => value == null ? null : _dailyContentToJson(value),
    onFresh: (_) => ref.invalidateSelf(),
  );
}

Map<String, dynamic> _dailyContentToJson(DailyContent content) => {
  'id': content.id,
  'kind': content.kind.name,
  'contentDate': content.contentDate.toIso8601String(),
  'body': content.body,
  'reference': content.reference,
};

DailyContent _dailyContentFromJson(Map<String, dynamic> json) => DailyContent(
  id: json['id'] as String,
  kind: DailyContentKind.values.byName(json['kind'] as String),
  contentDate: DateTime.parse(json['contentDate'] as String),
  body: json['body'] as String,
  reference: json['reference'] as String?,
);
