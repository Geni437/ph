import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/testimony_tracker_repository_impl.dart';
import '../../domain/entities/testimony.dart';

part 'my_testimonies_provider.g.dart';

@riverpod
Future<List<Testimony>> myTestimonies(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(testimonyTrackerRepositoryProvider);
  final result = await repository.getMyTestimonies(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
