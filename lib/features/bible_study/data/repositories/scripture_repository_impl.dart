import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/scripture_passage.dart';
import '../../domain/repositories/scripture_repository.dart';
import '../datasources/scripture_remote_datasource.dart';

part 'scripture_repository_impl.g.dart';

class ScriptureRepositoryImpl implements ScriptureRepository {
  ScriptureRepositoryImpl(this._dataSource);

  final ScriptureRemoteDataSource _dataSource;

  @override
  Future<Result<ScripturePassage>> getPassage(String reference) async {
    // Admins can enter multiple citations separated by `;`
    // (e.g. "Hebrews 11:1; James 2:17") — the API resolves one
    // reference per call, so only the first is fetched.
    final String firstReference = reference.split(';').first.trim();
    try {
      final json = await _dataSource.getPassageJson(firstReference);
      return Result.success(_passageFromJson(json));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  ScripturePassage _passageFromJson(Map<String, dynamic> json) {
    final List<dynamic> rawVerses = json['verses'] as List<dynamic>? ?? [];
    return ScripturePassage(
      reference: json['reference'] as String? ?? '',
      translationName: json['translation_name'] as String? ?? '',
      verses: rawVerses
          .cast<Map<String, dynamic>>()
          .map(
            (row) => ScriptureVerse(
              number: row['verse'] as int,
              text: (row['text'] as String).trim(),
            ),
          )
          .toList(),
    );
  }
}

@riverpod
ScriptureRepository scriptureRepository(Ref ref) {
  final dio = ref.watch(dioClientProvider);
  return ScriptureRepositoryImpl(ScriptureRemoteDataSource(dio));
}
