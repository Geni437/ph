import 'package:freezed_annotation/freezed_annotation.dart';

import 'sermon.dart';

part 'sermon_progress.freezed.dart';

/// One row of "History"/"Continue Watching" — a sermon joined with the
/// signed-in user's playback progress for it. Both views are derived from
/// the same query (`LiveChurchRepository.getPlaybackHistory`), not two
/// separate fetches.
@freezed
sealed class SermonProgress with _$SermonProgress {
  const factory SermonProgress({
    required Sermon sermon,
    required int positionSeconds,
    required DateTime updatedAt,
    int? durationSeconds,
  }) = _SermonProgress;
}

extension SermonProgressX on SermonProgress {
  /// True once far enough through that it's fair to consider "finished"
  /// rather than something to resume — used to separate "Continue
  /// Watching" from the full "History" list.
  bool get isFinished {
    final int? duration = durationSeconds;
    if (duration == null || duration <= 0) return false;
    return positionSeconds >= duration - 5;
  }
}
