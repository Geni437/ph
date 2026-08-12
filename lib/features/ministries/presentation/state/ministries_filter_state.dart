import 'package:freezed_annotation/freezed_annotation.dart';

part 'ministries_filter_state.freezed.dart';

@freezed
sealed class MinistriesFilterState with _$MinistriesFilterState {
  const factory MinistriesFilterState({
    @Default('') String searchQuery,
    String? categoryId,
  }) = _MinistriesFilterState;
}
