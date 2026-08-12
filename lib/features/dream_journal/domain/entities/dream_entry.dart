import 'package:freezed_annotation/freezed_annotation.dart';

import 'dream_mood.dart';

part 'dream_entry.freezed.dart';

/// A member's own dream entry — full view, since the member always
/// sees everything they wrote regardless of `isShared`. The first
/// entity in this codebase's member-facing surface that supports a
/// real update (not just insert or a toggle) — see
/// `DreamJournalRepository.updateEntry`.
@freezed
sealed class DreamEntry with _$DreamEntry {
  const factory DreamEntry({
    required String id,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    required DateTime createdAt,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
    String? tagName,
    String? interpretationReply,
    DateTime? repliedAt,
  }) = _DreamEntry;
}
