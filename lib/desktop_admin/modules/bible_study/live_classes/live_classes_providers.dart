import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'live_class.dart';
import 'live_classes_repository.dart';

final Provider<LiveClassesRepository> liveClassesRepositoryProvider =
    Provider<LiveClassesRepository>((ref) => LiveClassesRepository(Supabase.instance.client));

// Riverpod 3 does not export a public name for this family type.
// ignore: specify_nonobvious_property_types
final courseLiveClassesProvider = FutureProvider.autoDispose.family<List<AdminLiveClass>, String>(
  (ref, courseId) => ref.watch(liveClassesRepositoryProvider).list(courseId),
  retry: (_, _) => null,
);
