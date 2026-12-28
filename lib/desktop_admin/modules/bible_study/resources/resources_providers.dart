import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../features/live_church/data/datasources/media_server_remote_datasource.dart';
import '../../../../features/live_church/presentation/providers/media_server_provider.dart';
import 'bible_study_resource.dart';
import 'resources_repository.dart';

final Provider<ResourcesRepository> resourcesRepositoryProvider = Provider<ResourcesRepository>((ref) {
  final MediaServerRemoteDataSource media = ref.watch(mediaServerRemoteDataSourceProvider);
  return ResourcesRepository(Supabase.instance.client, deleteMedia: media.deleteMediaItem);
});

// Riverpod 3 does not export a public name for this family type.
// ignore: specify_nonobvious_property_types
final courseResourcesProvider = FutureProvider.autoDispose.family<List<BibleStudyResource>, String>(
  (ref, courseId) => ref.watch(resourcesRepositoryProvider).list(courseId),
);
