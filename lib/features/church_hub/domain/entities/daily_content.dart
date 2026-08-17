import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_content.freezed.dart';

enum DailyContentKind { verse, declaration }

@freezed
sealed class DailyContent with _$DailyContent {
  const factory DailyContent({
    required String id,
    required DailyContentKind kind,
    required DateTime contentDate,
    required String body,
    String? reference,
  }) = _DailyContent;
}
