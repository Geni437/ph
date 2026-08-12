import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund.freezed.dart';

@freezed
sealed class Fund with _$Fund {
  const factory Fund({
    required String id,
    required String name,
    String? description,
  }) = _Fund;
}
