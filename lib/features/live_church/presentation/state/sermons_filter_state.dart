import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermons_filter_state.freezed.dart';

/// "Podcasts" is not a separate content type — it's the same sermon list
/// filtered to audio-first content (see [SermonsTab.podcasts]).
enum SermonsTab { sermons, podcasts }

enum SermonsSortBy { newest, mostPopular }

@freezed
sealed class SermonsFilterState with _$SermonsFilterState {
  const factory SermonsFilterState({
    @Default('') String searchQuery,
    String? categoryId,
    @Default(SermonsTab.sermons) SermonsTab tab,
    @Default(SermonsSortBy.newest) SermonsSortBy sortBy,
  }) = _SermonsFilterState;
}
